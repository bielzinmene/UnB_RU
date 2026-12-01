class SessoesEstudantesController < ApplicationController
  include GerenciaSessao

  def new; end

  def create
    matricula = params[:matricula].to_s.strip
    senha = params[:senha].to_s

    return recusar_login("Matrícula e senha são obrigatórias.") if matricula.blank? || senha.blank?

    estudante = User.find_by(role: "estudante", matricula: matricula)
    return recusar_login("Matrícula ou senha incorreta.") unless estudante&.authenticate(senha)

    iniciar_sessao(estudante, destino: root_path, mensagem: "Login realizado com sucesso.")
  end

  def destroy
    encerrar_sessao(destino: login_estudante_path)
  end
end
