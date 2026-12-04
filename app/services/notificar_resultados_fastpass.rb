# Entrega das notificações do resultado do FastPass.
#
# A partir de uma hora antes do turno, cada inscrição de um sorteio concluído
# recebe uma única notificação, dizendo se o estudante ganhou e em qual faixa.
# Processar de novo não duplica notificações.
class NotificarResultadosFastpass
  # Notifica as inscrições dos turnos com sorteio concluído.
  #
  # Argumentos: +agora+ (horário de referência, padrão +Time.current+) e
  # +turno+ opcional para processar só esse turno.
  # Retorno: nenhum relevante.
  # Efeitos: cria +NotificacaoFastpass+ para as inscrições com resultado
  # definido em turnos que começam em até uma hora. Turnos com sorteio aberto
  # são ignorados, mesmo quando informados explicitamente.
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

  # Cria a notificação da inscrição, se ainda não existir.
  #
  # Argumentos: +inscricao+, seu +turno+ e o horário +agora+.
  # Retorno: a +NotificacaoFastpass+ existente ou criada.
  # Efeitos: grava a notificação. Se outro processo gravar a mesma
  # notificação ao mesmo tempo, o erro de unicidade é ignorado.
  def self.notificar(inscricao, turno, agora)
    NotificacaoFastpass.find_or_create_by!(inscricao_fastpass_id: inscricao.id) do |notificacao|
      notificacao.mensagem = mensagem_do_resultado(inscricao, turno)
      notificacao.enviada_em = agora
    end
  rescue ActiveRecord::RecordNotUnique
    raise unless NotificacaoFastpass.exists?(inscricao_fastpass_id: inscricao.id)
  end

  # Monta o texto do resultado da inscrição.
  #
  # Argumentos: +inscricao+ e +turno+.
  # Retorno: mensagem de vitória com a faixa sorteada ou mensagem de derrota.
  # Efeitos: nenhum.
  def self.mensagem_do_resultado(inscricao, turno)
    refeicao = "#{turno.tipo_refeicao} de #{turno.data.strftime('%d/%m/%Y')}"
    return "Você não ganhou o FastPass para #{refeicao}." unless inscricao.sorteado?

    faixa = inscricao.faixa_fastpass
    "Você ganhou o FastPass para #{refeicao}, das #{faixa.inicio} às #{faixa.fim}."
  end

  private_class_method :notificar, :mensagem_do_resultado
end
