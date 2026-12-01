Então("devo estar autenticado como o estudante recém-cadastrado {string}") do |matricula|
  estudante = User.find_by!(role: "estudante", matricula: matricula)
  expect(page.driver.request.session[:user_id]).to eq(estudante.id)
  expect(page).to have_content("Conta criada com sucesso.")
end
