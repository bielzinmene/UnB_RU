# language: pt
# Complementa a issue 10 sem alterar os cenários entregues na Sprint 2.

Funcionalidade: Consulta do cardápio com a programação semanal
  Como estudante, quero consultar as refeições do dia mesmo quando elas ainda
  não foram cadastradas no banco, para planejar minha ida ao RU.

  Contexto:
    Dado que a data atual é 16/10/2026

  Cenário: Consultar o JSON semanal quando não há refeições cadastradas para hoje
    Dado que não há refeições cadastradas para hoje no banco
    E que o JSON semanal de demonstração está disponível
    E que o horário atual é "16:00"
    Quando acesso o cardápio
    Então devo visualizar café da manhã, almoço e jantar
    E devo visualizar as seguintes opções da programação semanal:
      | refeição      | padrão              | ovolactovegetariana | vegetariana estrita |
      | Café da manhã | Pão com queijo      | Cuscuz com ovo     | Cuscuz com legumes  |
      | Almoço        | Frango ao molho     | Omelete de forno   | Grão-de-bico        |
      | Jantar        | Peixe assado        | Panqueca de ricota | Ensopado de lentilha |
    E a consulta não deve cadastrar refeições no banco
