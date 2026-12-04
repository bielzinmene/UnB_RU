class InscricoesFastpassController < ApplicationController
  before_action :exigir_estudante

  def index
    @turnos = TurnoFastpass.includes(:faixas_fastpass).order(:data, :inicio)
    @inscricoes = usuario_atual.inscricoes_fastpass.includes(:turno_fastpass, :faixa_fastpass, :notificacao_fastpass)
      .order(created_at: :desc)
  end

  def create
    faixa = FaixaFastpass.find_by(id: params[:faixa_fastpass_id])
    return recusar("A faixa escolhida não existe.") unless faixa

    turno = faixa.turno_fastpass
    return recusar("A faixa não pertence ao turno escolhido.") unless turno_escolhido?(turno)

    inscricao = registrar_inscricao(turno, faixa)

    if inscricao.persisted?
      redirect_to inscricoes_fastpass_path, notice: "Inscrição no FastPass registrada."
    else
      recusar(inscricao.errors.full_messages.to_sentence)
    end
  rescue ActiveRecord::RecordNotUnique
    recusar("Você já possui inscrição para este dia e turno.")
  end

  private

  ##
  # Recebe o +turno+ da faixa e indica se é compatível com o turno informado
  # na requisição. Sem turno explícito, aceita o turno da faixa. Não grava dados.
  def turno_escolhido?(turno)
    turno_id = params[:turno_fastpass_id].presence
    turno_id.nil? || turno_id.to_s == turno.id.to_s
  end

  ##
  # Recebe o +turno+ e a +faixa+ e retorna a inscrição do estudante atual,
  # com erros de validação em caso de recusa. Persiste a inscrição válida
  # sob o mesmo bloqueio do turno usado para confirmar o sorteio.
  def registrar_inscricao(turno, faixa)
    turno.with_lock do
      usuario_atual.inscricoes_fastpass.create(turno_fastpass: turno, faixa_fastpass: faixa)
    end
  end

  def exigir_estudante
    return if usuario_atual&.estudante?

    redirect_to login_estudante_path,
      alert: "Você precisa se autenticar como estudante para continuar."
  end

  def recusar(mensagem)
    redirect_to inscricoes_fastpass_path, alert: mensagem
  end
end
