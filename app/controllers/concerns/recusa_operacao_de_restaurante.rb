# Tratamento comum das regras violadas na gestão de restaurantes e catracas:
# um +GerenciarRestauranteCatraca::ErroValidacao+ leva de volta à listagem de
# restaurantes com a mensagem do erro.
module RecusaOperacaoDeRestaurante
  extend ActiveSupport::Concern

  included do
    rescue_from GerenciarRestauranteCatraca::ErroValidacao, with: :recusar_operacao
  end

  private

  # Volta à listagem de restaurantes mostrando a regra de negócio violada.
  #
  # Argumentos: +erro+, um +GerenciarRestauranteCatraca::ErroValidacao+.
  # Retorno: redireciona a +restaurantes_path+ com +alert+.
  # Efeitos: nenhum no banco.
  def recusar_operacao(erro)
    redirect_to restaurantes_path, alert: erro.message
  end
end
