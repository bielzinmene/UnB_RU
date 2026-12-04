# Converte o valor digitado para BigDecimal e recusa valores inválidos.
class ValorDaRecarga
  # Erro usado quando o valor informado não pode ser aceito.
  class ValorInvalido < StandardError; end

  # Converte o valor informado no formulário.
  # Recebe: texto como "R$15,00", "15.00" ou "15".
  # Retorna: um BigDecimal positivo ou lança ValorInvalido.
  # Não altera o banco. O limite de saldo é conferido no serviço da recarga.
  def self.converter(texto)
    valor = texto.to_s.strip.sub(/\AR\$\s*/, "")

    if valor.empty?
      raise ValorInvalido, "Selecione um valor"
    end

    if valor.match?(/\A-?\d+[,.]\d\z/)
      raise ValorInvalido, "Complete as casas decimais"
    end

    unless valor.match?(/\A-?\d+(?:[,.]\d{2})?\z/)
      raise ValorInvalido, "Informe um valor válido"
    end

    quantia = BigDecimal(valor.tr(",", "."))

    if quantia.zero?
      raise ValorInvalido, "Selecione um valor"
    end

    if quantia.negative?
      raise ValorInvalido, "Selecione um valor positivo"
    end

    quantia
  end
end
