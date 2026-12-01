# language: pt
# Complementa o cadastro original sem alterar os cenários da Sprint 2.

Funcionalidade: Acesso à conta recém-criada
  Como estudante que acabou de se cadastrar
  Quero entrar automaticamente na minha conta
  Para usar os serviços do RU sem informar minhas credenciais novamente.

  Contexto:
    Dado que a data atual é 15/10/2026

  Cenário: Autenticar o estudante logo após o cadastro válido
    Dado que não existe conta com a matrícula "241020803"
    Quando preencho o cadastro com nome "Joaquim Silva", matrícula "241020803", senha "12345Aa@" e confirmação "12345Aa@"
    E solicito a criação da conta
    Então devo estar autenticado como o estudante recém-cadastrado "241020803"
    E devo ser direcionado à página inicial
    E devo visualizar a opção de sair da conta

  Cenário: Ignorar pedido de perfil de administrador no cadastro público
    Dado que não existe conta com a matrícula "241020804"
    Quando envio o cadastro de "Ana Souza" com matrícula "241020804" e peço o perfil "administrador"
    Então a conta "241020804" deve ser criada como estudante
    E não devo acessar a área administrativa com essa conta
