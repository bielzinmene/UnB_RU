Então("devo estar autenticado como o estudante recém-cadastrado {string}") do |matricula|
  estudante = User.find_by!(role: "estudante", matricula: matricula)
  expect(page.driver.request.session[:user_id]).to eq(estudante.id)
  expect(page).to have_content("Conta criada com sucesso.")
end

Quando("envio o cadastro de {string} com matrícula {string} e peço o perfil {string}") do |nome, matricula, role|
  page.driver.post cadastro_path, user: {
    nome: nome, matricula: matricula,
    password: "Teste@1234", password_confirmation: "Teste@1234",
    role: role
  }
end

Então("a conta {string} deve ser criada como estudante") do |matricula|
  estudante = User.find_by!(matricula: matricula)
  expect(estudante.role).to eq("estudante")
  expect(page.driver.request.session[:user_id]).to eq(estudante.id)
end

Então("não devo acessar a área administrativa com essa conta") do
  visit restaurantes_path
  expect(page).to have_current_path(login_funcionario_path)
  expect(page).to have_content("Faça login como administrador para continuar.")
end
