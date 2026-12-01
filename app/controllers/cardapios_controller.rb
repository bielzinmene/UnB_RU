class CardapiosController < ApplicationController
  def show
    persistidas = refeicoes_persistidas
    semanais = CardapioSemanal.para(Date.current)
    @refeicoes = (semanais.map { |refeicao| persistidas.delete(refeicao.tipo) || refeicao } + persistidas.values).sort_by(&:inicio)
  end

  private

  def refeicoes_persistidas
    Refeicao.na_data(Date.current).index_by(&:tipo)
  rescue ActiveRecord::ConnectionNotEstablished, ActiveRecord::StatementInvalid => erro
    Rails.logger.warn("Consulta ao cardápio no banco indisponível: #{erro.class}")
    @cardapio_banco_indisponivel = true
    {}
  end
end
