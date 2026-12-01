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

Dado("que existe uma conta de administrador para o RU") do
  @administrador_ru = User.create!(
    nome: "Admin do RU", role: "administrador", siape: "654321-0", password: "Teste@1234"
  )
end

Quando("entro pelo formulário de funcionário com essa conta") do
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: @administrador_ru.siape
  fill_in "Senha de Acesso", with: "Teste@1234"
  click_button "Entrar"
  expect(page).to have_current_path(area_funcionario_path)
end

Quando("abro a gestão de restaurantes") do
  visit restaurantes_path
end

Então("devo acessar a gestão como administrador") do
  expect(page).to have_current_path(restaurantes_path)
  expect(page.driver.request.session[:user_id]).to eq(@administrador_ru.id)
  expect(page).to have_content("Restaurantes")
end

Dado("que duas contas antigas compartilham o identificador {string}") do |identificador|
  User.create!(nome: "Aline", role: "funcionario", siape: identificador, password: "Teste@1234")
  outra_conta = User.create!(
    nome: "Bruno", role: "funcionario", sigaa: "bruno.ru", password: "Outra@1234"
  )
  # Simula um registro legado, anterior à validação contra identificadores duplicados.
  outra_conta.update_column(:sigaa, identificador)
end

Quando("tento entrar como funcionário com o identificador {string} e senha {string}") do |identificador, senha|
  visit login_funcionario_path
  fill_in "Matrícula SIAPE ou usuário SIGAA", with: identificador
  fill_in "Senha de Acesso", with: senha
  click_button "Entrar"
end

Então("o login de funcionário deve ser recusado sem criar sessão") do
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Não foi possível entrar. Confira sua matrícula SIAPE ou usuário SIGAA e sua senha.")
  expect(page.driver.request.session[:user_id]).to be_nil
end
