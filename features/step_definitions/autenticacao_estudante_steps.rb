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
