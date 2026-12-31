*** Settings ***
Resource    recursos/estoque.resource

*** Test Cases ***
Compra Antiga Também Acerta O Estoque
    VAR    &{busca}    query=TESTE-003
    ${achados}=    POST    ${URL}/api/Produtos/tudo    json=${busca}    expected_status=200
    VAR    ${PRODUTO}    ${achados.json()}[0][idProduto]    scope=TEST
    ${fornecedores}=    GET    ${URL}/api/Fornecedores    expected_status=200
    VAR    ${FORNECEDOR}    ${fornecedores.json()}[0][idFornecedor]    scope=TEST
    ${compras}=    GET    ${URL}/api/Compras/idProduto/${PRODUTO}    expected_status=200
    Log    ${compras.json()}    console=True
    Saldo Deve Ser    ${DEPOSITO}    14
    VAR    ${COMPRA}    ${1}    scope=TEST
    Mudar A Compra Para    10
    Saldo Deve Ser    ${DEPOSITO}    17
    Excluir A Compra
    Saldo Deve Ser    ${DEPOSITO}    7
    VAR    ${COMPRA}    ${3}    scope=TEST
    Mudar A Compra Para    1
    Excluir A Compra
    Saldo Deve Ser    ${DEPOSITO}    7
    VAR    ${COMPRA}    ${2}    scope=TEST
    Excluir A Compra
    Saldo Deve Ser    ${DEPOSITO}    0
