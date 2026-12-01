Dado("que tenho uma conta de estudante cadastrada") do
  @senha_estudante = "Teste@1234"
  @estudante_login = User.create!(
    nome: "Ana do portal", matricula: "241020803", role: "estudante",
    password: @senha_estudante, password_confirmation: @senha_estudante
  )
end

Quando("informo minha matrícula e senha corretas") do
  visit login_estudante_path
  fill_in "Matrícula", with: @estudante_login.matricula
  fill_in "Senha de Acesso", with: @senha_estudante
end

Quando("solicito a entrada como estudante") do
  click_button "Entrar"
end

Então("devo ser autenticado na minha conta de estudante") do
  expect(page).to have_content("Login realizado com sucesso.")
  expect(page.driver.request.session[:user_id]).to eq(@estudante_login.id)
end

Então("devo ser direcionado à página inicial") do
  expect(page).to have_current_path(root_path)
end

Então("devo visualizar a opção de sair da conta") do
  expect(page).to have_button("Sair da conta")
  expect(page).not_to have_link("Entrar como estudante")
end

Quando("informo minha matrícula com uma senha incorreta") do
  visit login_estudante_path
  fill_in "Matrícula", with: @estudante_login.matricula
  fill_in "Senha de Acesso", with: "Outra@1234"
end

Então("não devo ser autenticado como estudante") do
  expect(page.driver.request.session[:user_id]).to be_nil
  expect(page).not_to have_button("Sair da conta")
end

Então("devo permanecer na página de login do estudante") do
  expect(page).to have_current_path(login_estudante_path)
  expect(page).to have_css("h1", text: "Login do estudante")
  expect(page).to have_button("Entrar")
end

Dado("que não existe conta de estudante com a matrícula {string}") do |matricula|
  expect(User.exists?(role: "estudante", matricula: matricula)).to be(false)
end

Quando("informo a matrícula {string} e uma senha no login do estudante") do |matricula|
  visit login_estudante_path
  fill_in "Matrícula", with: matricula
  fill_in "Senha de Acesso", with: "Teste@1234"
end

Quando("envio o login do estudante com matrícula {string} e senha {string}") do |matricula, senha|
  # Envia a requisição diretamente para exercitar a validação do servidor.
  # O navegador bloqueia formulários HTML com campos marcados como obrigatórios.
  page.driver.post login_estudante_path, matricula: matricula, senha: senha
end
