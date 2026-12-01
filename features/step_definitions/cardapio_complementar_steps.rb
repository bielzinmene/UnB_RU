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
