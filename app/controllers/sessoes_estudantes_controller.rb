# Controla o login e a saída de contas com perfil de estudante.
class SessoesEstudantesController < ApplicationController
  include GerenciaSessao

  # Exibe o formulário de login do estudante.
  # Argumentos: nenhum. Retorno: página do formulário. Efeitos: nenhum.
  def new; end

  # Valida matrícula e senha e abre a sessão da conta estudantil encontrada.
  # Argumentos: lê +matricula+ e +senha+ dos parâmetros HTTP.
  # Retorno: redireciona ao início no sucesso ou responde 422 no erro.
  # Efeitos: no sucesso, substitui a sessão; no erro, exibe um alerta genérico.
  def create
    matricula = params[:matricula].to_s.strip
    senha = params[:senha].to_s

    return recusar_login("Matrícula e senha são obrigatórias.") if matricula.blank? || senha.blank?

    estudante = User.find_by(role: "estudante", matricula: matricula)
    return recusar_login("Matrícula ou senha incorreta.") unless estudante&.authenticate(senha)

    iniciar_sessao(estudante, destino: root_path, mensagem: "Login realizado com sucesso.")
  end

  # Encerra a sessão do estudante.
  # Argumentos: nenhum. Retorno: redireciona ao login do estudante.
  # Efeitos: apaga a sessão corrente.
  def destroy
    encerrar_sessao(destino: login_estudante_path)
  end
end
