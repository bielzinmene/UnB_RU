Dado("que não há refeições cadastradas para hoje no banco") do
  Refeicao.where(data: Date.current).delete_all
  @quantidade_refeicoes_antes_da_consulta = Refeicao.count
end

Dado("que o JSON semanal de demonstração está disponível") do
  ENV["CARDAPIO_FILE"] = Rails.root.join("features/fixtures/cardapio_semanal.json").to_s
end

Então("devo visualizar as seguintes opções da programação semanal:") do |tabela|
  expect(page).to have_css("section.meal-card", count: tabela.hashes.size)
  tabela.hashes.each do |opcoes|
    within("section.meal-card", text: opcoes.fetch("refeição")) do
      expect(page).to have_content(opcoes.fetch("padrão"))
      expect(page).to have_content(opcoes.fetch("ovolactovegetariana"))
      expect(page).to have_content(opcoes.fetch("vegetariana estrita"))
    end
  end
end

Então("a consulta não deve cadastrar refeições no banco") do
  expect(Refeicao.where(data: Date.current)).to be_empty
  expect(Refeicao.count).to eq(@quantidade_refeicoes_antes_da_consulta)
end

Dado("que o almoço de hoje foi cadastrado no banco com opções atualizadas") do
  Refeicao.create!(
    data: Date.current, tipo: "almoco", inicio: "11:00", fim: "14:30",
    opcao_padrao: "Arroz com frango atualizado",
    opcao_ovolactovegetariana: "Quiche atualizada",
    opcao_vegetariana_estrita: "Lentilha atualizada"
  )
end

Então("devo visualizar as opções atualizadas do almoço") do
  within("section.meal-card", text: "Almoço") do
    expect(page).to have_content("Arroz com frango atualizado")
    expect(page).to have_content("Quiche atualizada")
    expect(page).to have_content("Lentilha atualizada")
  end
end

Então("não devo visualizar as opções antigas do almoço no JSON") do
  within("section.meal-card", text: "Almoço") do
    expect(page).not_to have_content("Frango ao molho")
    expect(page).not_to have_content("Omelete de forno")
    expect(page).not_to have_content("Grão-de-bico")
  end
end

Então("devo visualizar as três refeições do dia") do
  expect(page).to have_css("section.meal-card", count: 3)
end

Então("devo visualizar café da manhã e jantar do JSON semanal") do
  within("section.meal-card", text: "Café da manhã") do
    expect(page).to have_content("Pão com queijo")
    expect(page).to have_content("Cuscuz com ovo")
    expect(page).to have_content("Cuscuz com legumes")
  end

  within("section.meal-card", text: "Jantar") do
    expect(page).to have_content("Peixe assado")
    expect(page).to have_content("Panqueca de ricota")
    expect(page).to have_content("Ensopado de lentilha")
  end
end

Dado("que a consulta das refeições no banco está indisponível") do
  @consulta_original_refeicao = Refeicao.method(:na_data)
  Refeicao.define_singleton_method(:na_data) do |_data|
    raise ActiveRecord::ConnectionNotEstablished, "falha simulada ao consultar refeições"
  end
end

Dado("que o JSON semanal está indisponível") do
  ENV["CARDAPIO_FILE"] = Rails.root.join("cardapio-inexistente.json").to_s
end

Então("devo visualizar aviso de que a programação vem do JSON semanal") do
  expect(page).to have_content("O banco de dados está indisponível. Exibindo a programação semanal; alterações de hoje podem não aparecer.")
end

After do
  Refeicao.define_singleton_method(:na_data, @consulta_original_refeicao) if @consulta_original_refeicao
end
