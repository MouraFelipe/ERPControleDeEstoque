*** Settings ***
Documentation       As regras do estoque. Cada teste nasceu de um erro que o sistema tinha.
Resource            recursos/estoque.resource
Test Setup          Preparar Produto Com Saldo    10
Test Tags           estoque


*** Test Cases ***
Saída Maior Que O Saldo É Recusada
    [Documentation]    Na movimentação genérica dava para tirar mais do que havia, e o estoque ficava negativo.
    ${resposta}=    Movimentar    ${SAIDA}    15    situacao=400
    Should Contain    ${resposta.json()}[message]    Saldo insuficiente
    Saldo Deve Ser    ${LOJA}    10
    Movimentar    ${SAIDA}    10
    Saldo Deve Ser    ${LOJA}    0

Mudar A Compra Acerta O Estoque
    [Documentation]    A compra mudava, mas a entrada no estoque continuava como estava.
    Comprar    5
    Saldo Deve Ser    ${DEPOSITO}    5
    Mudar A Compra Para    8
    Saldo Deve Ser    ${DEPOSITO}    8
    Mudar A Compra Para    3
    Saldo Deve Ser    ${DEPOSITO}    3

Excluir A Compra Tira Do Estoque
    [Documentation]    A compra sumia, mas a mercadoria continuava no estoque.
    Comprar    5
    Excluir A Compra
    Saldo Deve Ser    ${DEPOSITO}    0

Compra Que Já Saiu Do Estoque Não Pode Ser Excluída
    [Documentation]    Se parte da compra já foi usada, desfazer deixaria o depósito negativo.
    Comprar    5
    Transferir Para A Loja    4
    ${resposta}=    Excluir A Compra    situacao=400
    Should Contain    ${resposta.json()}[message]    Saldo insuficiente
    Mudar A Compra Para    3    situacao=400
    Saldo Deve Ser    ${DEPOSITO}    1

Só Gestor Autoriza
    [Documentation]    A tela pede um gestor, mas qualquer funcionário com senha conseguia autorizar.
    ${vendedor}=    Criar Funcionário Do Setor    Vendas
    ${resposta}=    Vender    1    situacao=400    autorizador=${vendedor}
    Should Contain    ${resposta.json()}[message]    Gestor
    Movimentar    ${SAIDA}    1    situacao=400    autorizador=${vendedor}
    Saldo Deve Ser    ${LOJA}    10

Vendas Ao Mesmo Tempo Não Passam Do Saldo
    [Documentation]    Com 10 no estoque, duas vendas de 10 no mesmo instante passavam as duas.
    [Setup]    NONE
    FOR    ${rodada}    IN RANGE    3
        Preparar Produto Com Saldo    10
        ${passaram}=    Vender Ao Mesmo Tempo    10    caixas=${10}
        Should Be Equal As Integers    ${passaram}    1
        ...    msg=Só havia saldo para 1 venda, mas ${passaram} passaram.    values=False
        Saldo Deve Ser    ${LOJA}    0
    END

A Senha Dos Funcionários Não Sai Pela API
    [Documentation]    A lista de funcionários mostrava a senha de todos, sem pedir login.
    [Setup]    NONE
    ${pessoa}=    GET    ${URL}/api/Funcionarios/email/${EMAIL_GESTOR}    expected_status=200
    FOR    ${rota}    IN    ?showPassword=true    /${pessoa.json()}[idFuncionario]    /email/${EMAIL_GESTOR}
        ${resposta}=    GET    ${URL}/api/Funcionarios${rota}    expected_status=200
        ${pessoas}=    Evaluate    $resposta.json() if isinstance($resposta.json(), list) else [$resposta.json()]
        ${expostas}=    Evaluate    [p["nome"] for p in $pessoas if p.get("senha")]
        Should Be Empty    ${expostas}    msg=Em /api/Funcionarios${rota} dá para ver a senha de: ${expostas}
    END

Editar Funcionário Não Mexe Na Senha
    [Documentation]    A tela de edição mostrava a senha e pedia para digitar de novo, mas a mudança era ignorada.
    [Setup]    NONE
    ${id}=    Criar Funcionário Do Setor    Vendas
    ${pessoa}=    GET    ${URL}/api/Funcionarios/${id}    expected_status=200
    VAR    &{mudanca}    &{pessoa.json()}    nome=Nome Novo    senha=${EMPTY}
    PUT    ${URL}/api/Funcionarios/${id}    json=${mudanca}    expected_status=200
    VAR    &{login}    email=${mudanca.email}    senha=${SENHA}
    ${entrou}=    POST    ${URL}/api/Auth/login    json=${login}    expected_status=200
    Should Be Equal    ${entrou.json()}[funcionario][nome]    Nome Novo
