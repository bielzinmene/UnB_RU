class NotificarResultadosFastpass
  def self.executar(agora: Time.current, turno: nil)
    turnos = TurnoFastpass.where.not(sorteio_concluido_em: nil)
    turnos = turnos.where(id: turno.id) if turno

    turnos.find_each do |item|
      next if agora < item.inicio_em - 1.hour

      item.inscricoes_fastpass.where.not(sorteado: nil).includes(:faixa_fastpass).find_each do |inscricao|
        notificar(inscricao, item, agora)
      end
    end
  end

  ##
  # Recebe a +inscricao+, seu +turno+ e o horário +agora+. Retorna a notificação
  # existente ou cria uma única notificação para a inscrição.
  def self.notificar(inscricao, turno, agora)
    NotificacaoFastpass.find_or_create_by!(inscricao_fastpass_id: inscricao.id) do |notificacao|
      notificacao.mensagem = mensagem_do_resultado(inscricao, turno)
      notificacao.enviada_em = agora
    end
  end

  ##
  # Monta o texto para a +inscricao+ no +turno+. Retorna uma mensagem de
  # derrota ou de vitória com a faixa sorteada. Não grava dados.
  def self.mensagem_do_resultado(inscricao, turno)
    refeicao = "#{turno.tipo_refeicao} de #{turno.data.strftime('%d/%m/%Y')}"
    return "Você não ganhou o FastPass para #{refeicao}." unless inscricao.sorteado?

    faixa = inscricao.faixa_fastpass
    "Você ganhou o FastPass para #{refeicao}, das #{faixa.inicio} às #{faixa.fim}."
  end

  private_class_method :notificar, :mensagem_do_resultado
end
