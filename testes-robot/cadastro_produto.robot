*** Settings ***
Documentation       Login e cadastro de produto, do jeito que o usuário faz.
Resource            recursos/erp.resource
Test Setup          Abrir ERP
Test Teardown       Fechar ERP
Test Tags           smoke


*** Test Cases ***
Cadastrar Produto E Encontrar Na Lista
    ${codigo}=    Gerar Código De Barras
    ${descricao}=    Set Variable    Produto do Robô ${codigo}
    Entrar No ERP
    Cadastrar Produto    ${descricao}    ${codigo}
    Deve Aparecer No Flutter    Produto cadastrado com sucesso!
    Produto Deve Estar Na API    ${descricao}    ${codigo}
    Pesquisar Produto    ${codigo}
    Deve Aparecer No Flutter    ${descricao}

Senha Errada Não Entra
    Entrar Com    ${USUARIO}    senha-errada
    Deve Aparecer No Flutter    Usuário ou Senha inválidos.
    Elemento Deve Aparecer No Flutter    login-entrar
