module GerenciaSessao
  private

  def iniciar_sessao(usuario, destino:, mensagem:)
    reset_session
    session[:user_id] = usuario.id
    redirect_to destino, notice: mensagem
  end

  def encerrar_sessao(destino:)
    reset_session
    redirect_to destino, notice: "Sessão encerrada."
  end

  def recusar_login(mensagem)
    flash.now[:alert] = mensagem
    render :new, status: :unprocessable_entity
  end
end
