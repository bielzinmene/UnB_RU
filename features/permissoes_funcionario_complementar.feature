# language: pt
# Complementa a autenticação original sem alterar os cenários da Sprint 2.

Funcionalidade: Permissões da área administrativa
  Como funcionário do RU
  Quero acessar apenas as funções autorizadas ao meu perfil
  Para manter separadas as operações e a administração.

  Cenário: Funcionário comum não acessa a gestão de restaurantes
    Dado que estou autenticado como funcionário comum
    Quando tento abrir a gestão de restaurantes
    Então devo ser enviado ao login de administrador
    E minha sessão de funcionário deve continuar ativa

  Cenário: Administrador entra pelo login de funcionário e acessa a gestão
    Dado que existe uma conta de administrador para o RU
    Quando entro pelo formulário de funcionário com essa conta
    E abro a gestão de restaurantes
    Então devo acessar a gestão como administrador

  Esquema do Cenário: Recusar login quando um identificador antigo pertence a duas contas
    Dado que duas contas antigas compartilham o identificador "123456-7"
    Quando tento entrar como funcionário com o identificador "123456-7" e senha "<senha>"
    Então o login de funcionário deve ser recusado sem criar sessão

    Exemplos:
      | senha      |
      | Teste@1234 |
      | Outra@1234 |
