class ValidarEntrada
  VALOR_REFEICAO = BigDecimal("2.50")

  def self.executar(matricula:, ponto_acesso:, ocorrido_em: Time.current,
    refeicao: refeicao_atual(ocorrido_em), valor_refeicao: VALOR_REFEICAO)
    new(
      matricula: matricula,
      ponto_acesso: ponto_acesso,
      ocorrido_em: ocorrido_em,
      refeicao: refeicao,
      valor_refeicao: valor_refeicao
    ).executar
  end

  def self.refeicao_atual(horario)
    case horario.hour
    when 0...10 then "Café"
    when 10...16 then "Almoço"
    else "Jantar"
    end
  end

  def initialize(matricula:, ponto_acesso:, ocorrido_em:, refeicao:, valor_refeicao:)
    @matricula = matricula.to_s.strip
    @ponto_acesso = ponto_acesso
    @ocorrido_em = ocorrido_em
    @refeicao = refeicao
    @valor_refeicao = BigDecimal(valor_refeicao.to_s)
  end

  def executar
    return bloquear("Ponto de acesso inativo") unless ponto_acesso.ativo?

    estudante = User.find_by(role: "estudante", matricula: matricula)
    return bloquear("Matrícula não encontrada") unless estudante

    estudante.with_lock do
      motivo = impedimento(estudante)
      motivo ? bloquear(motivo, estudante) : liberar(estudante)
    end
  end

  private

  attr_reader :matricula, :ponto_acesso, :ocorrido_em, :refeicao, :valor_refeicao

  ##
  # Recebe o +estudante+ e retorna o primeiro motivo de bloqueio, ou nil
  # quando o acesso é permitido. Consulta o banco sem alterar o saldo.
  def impedimento(estudante)
    return "Entrada já registrada para este turno" if entrada_anterior?(estudante)

    motivo = impedimento_fastpass(estudante) if ponto_acesso.fastpass?
    return motivo if motivo

    "Saldo insuficiente" if estudante.saldo < valor_para(estudante)
  end

  ##
  # Retorna o preço da refeição para o +estudante+, ou zero se for isento.
  # Calcula o valor sem realizar cobrança.
  def valor_para(estudante)
    estudante.isento? ? BigDecimal("0") : valor_refeicao
  end

  ##
  # Recebe o +estudante+ já validado e retorna o acesso liberado.
  # Registra o acesso e o consumo na transação que mantém o estudante bloqueado.
  def liberar(estudante)
    valor = valor_para(estudante)
    acesso = registrar("Liberado", estudante, valor)
    RegistrarConsumo.executar(
      usuario: estudante,
      restaurante: ponto_acesso.restaurante.nome,
      valor: valor.to_s("F"),
      ocorrido_em: ocorrido_em,
      referencia: "acesso-#{acesso.id}"
    )
    acesso
  end

  def entrada_anterior?(estudante)
    Acesso.where(user: estudante, resultado: "Liberado", refeicao: refeicao,
      ocorrido_em: ocorrido_em.all_day).exists?
  end

  def impedimento_fastpass(estudante)
    tipo_turno = refeicao == "Café" ? "Café da Manhã" : refeicao
    turno = TurnoFastpass.find_by(data: ocorrido_em.to_date, tipo_refeicao: tipo_turno)
    return "Resultado do FastPass indisponível" unless turno&.sorteio_concluido_em?

    inscricao = estudante.inscricoes_fastpass.find_by(turno_fastpass: turno)
    return "Estudante não sorteado para o FastPass" unless inscricao&.sorteado?

    "Fora da faixa FastPass sorteada" unless dentro_da_faixa?(inscricao.faixa_fastpass)
  end

  ##
  # Indica se o horário do acesso cai na +faixa+: inclui o início e exclui
  # o fim. Retorna um booleano sem gravar dados.
  def dentro_da_faixa?(faixa)
    minutos = (ocorrido_em.hour * 60) + ocorrido_em.min
    (faixa.inicio_minutos...faixa.fim_minutos).cover?(minutos)
  end

  def bloquear(motivo, estudante = nil)
    registrar("Bloqueado", estudante, 0, motivo)
  end

  def registrar(resultado, estudante, valor, motivo = nil)
    ponto_acesso.acessos.create!(
      user: estudante,
      matricula: matricula,
      ocorrido_em: ocorrido_em,
      refeicao: refeicao,
      resultado: resultado,
      motivo: motivo,
      valor_debitado: valor
    )
  end
end
