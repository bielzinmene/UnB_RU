class SessoesController < ApplicationController
  include GerenciaSessao

  def new; end

  def create
    identificador = params[:identificador].to_s.strip
    senha = params[:senha].to_s
    return recusar_login("Matrícula SIAPE/SIGAA e senha são obrigatórias.") if identificador.blank? || senha.blank?

    usuario = User.autenticar_funcionario(identificador, senha)
    unless usuario
      return recusar_login("Matrícula e/ou Senha de Acesso incorretos. Não há nenhuma conta com esses dados registrados no sistema.")
    end

    iniciar_sessao(usuario, destino: area_funcionario_path, mensagem: "Login realizado com sucesso.")
  end

  def destroy
    encerrar_sessao(destino: login_funcionario_path)
  end
end
