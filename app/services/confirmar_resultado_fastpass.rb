class ConfirmarResultadoFastpass
  class Erro < StandardError; end

  ##
  # Confirma o sorteio do +turno+ para os +ids_sorteados+.
  # Grava o resultado sob bloqueio do turno, agenda as notificações
  # e retorna o turno confirmado. Levanta Erro se a seleção for inválida.
  def self.executar(turno:, ids_sorteados:)
    ids = normalizar_ids(ids_sorteados)

    turno.with_lock do
      raise Erro, "O resultado deste turno já foi confirmado." if turno.sorteio_concluido_em?

      registrar_resultados(turno, ids)
      turno.update!(sorteio_concluido_em: Time.current)
    end

    NotificarResultadosFastpassJob.set(wait_until: turno.inicio_em - 1.hour).perform_later(turno.id)
    turno
  end

  ##
  # Converte +ids_sorteados+ em IDs inteiros sem duplicatas e retorna a lista.
  # Levanta Erro para valores inválidos. Não consulta nem altera o banco.
  def self.normalizar_ids(ids_sorteados)
    Array(ids_sorteados).map { |id| Integer(id.to_s, 10) }.uniq
  rescue ArgumentError, TypeError
    raise Erro, "Informe inscrições válidas para o sorteio."
  end

  ##
  # Valida os +ids+ contra as inscrições do +turno+ e grava o resultado de
  # cada inscrito. Retorna a lista de inscrições processadas.
  # Levanta Erro antes de gravar se algum ID não pertence ao turno.
  def self.registrar_resultados(turno, ids)
    inscricoes = turno.inscricoes_fastpass.to_a
    ids_validos = inscricoes.map(&:id)
    raise Erro, "Inscrição de outro turno ou inexistente." unless (ids - ids_validos).empty?

    inscricoes.each { |inscricao| inscricao.update!(sorteado: ids.include?(inscricao.id)) }
  end

  private_class_method :normalizar_ids, :registrar_resultados
end
