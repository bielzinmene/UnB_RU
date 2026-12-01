Dado("que estou autenticado como funcionário comum") do
  @funcionario_comum = User.create!(
    nome: "Aline", role: "funcionario", siape: "123456-7", password: "Teste@1234"
  )
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: @funcionario_comum.siape
  fill_in "Senha de Acesso", with: "Teste@1234"
  click_button "Entrar"
  expect(page).to have_current_path(area_funcionario_path)
end

Quando("tento abrir a gestão de restaurantes") do
  visit restaurantes_path
end

Então("devo ser enviado ao login de administrador") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Faça login como administrador para continuar.")
end

Então("minha sessão de funcionário deve continuar ativa") do
  expect(page.driver.request.session[:user_id]).to eq(@funcionario_comum.id)
  visit area_funcionario_path
  expect(page).to have_content(@funcionario_comum.nome)
end
