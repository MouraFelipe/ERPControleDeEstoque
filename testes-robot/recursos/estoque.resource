*** Settings ***
Documentation       Passos de estoque, direto na API. É a mesma regra da tela, testada em segundos.
Library             RequestsLibrary
Library             ${CURDIR}/juntos.py


*** Variables ***
${URL}              http://localhost:5010
# Números fixos no banco, criados pelo sql/DadosDeTeste.sql
${LOJA}             ${1}
${DEPOSITO}         ${2}
${ENTRADA}          ${1}
${SAIDA}            ${2}
# Usuário fictício, criado pelo sql/DadosDeTeste.sql
${EMAIL_GESTOR}     carlos@empresa.com
${SENHA}            123456


*** Keywords ***
Preparar Produto Com Saldo
    [Documentation]    Cria um produto só deste teste e põe a quantidade na loja.
    [Arguments]    ${quantidade}
    VAR    ${CODIGO}    ${{str(time.time_ns())[:13]}}    scope=TEST
    VAR    &{produto}    codBarras=${CODIGO}    descricao=Produto do Robô ${CODIGO}
    POST    ${URL}/api/Produtos    json=${produto}    expected_status=201
    VAR    &{busca}    query=${CODIGO}
    ${achados}=    POST    ${URL}/api/Produtos/tudo    json=${busca}    expected_status=200
    VAR    ${PRODUTO}    ${achados.json()}[0][idProduto]    scope=TEST
    ${pessoa}=    GET    ${URL}/api/Funcionarios/email/${EMAIL_GESTOR}    expected_status=200
    VAR    ${ID_GESTOR}    ${pessoa.json()}[idFuncionario]    scope=TEST
    IF    ${quantidade}    Movimentar    ${ENTRADA}    ${quantidade}
    Saldo Deve Ser    ${LOJA}    ${quantidade}

Movimentar
    [Documentation]    É a opção Genérica da tela Nova Movimentação.
    [Arguments]    ${tipo}    ${quantidade}    ${situacao}=201    ${autorizador}=${ID_GESTOR}
    ${agora}=    Evaluate    datetime.datetime.now().isoformat()    modules=datetime
    VAR    &{pedido}    idEstoque=${LOJA}    idTipoMovimentacaoEstoque=${tipo}    idProduto=${PRODUTO}
    ...    quantidade=${{int($quantidade)}}    idFuncionarioSolicitador=${ID_GESTOR}
    ...    idFuncionarioAutenticador=${autorizador}    senhaFuncionarioAutenticador=${SENHA}
    ...    dataHora=${agora}    observacao=Teste do robô
    ${resposta}=    POST    ${URL}/api/MovimentacoesEstoque    json=${pedido}    expected_status=any
    Deve Responder    ${resposta}    ${situacao}
    RETURN    ${resposta}

Pedido De Venda
    [Arguments]    ${quantidade}    ${autorizador}=${ID_GESTOR}
    VAR    &{pedido}    idProduto=${PRODUTO}    idEstoque=${LOJA}    quantidade=${{int($quantidade)}}
    ...    idFuncionarioSolicitador=${ID_GESTOR}    idFuncionarioAutenticador=${autorizador}
    ...    senhaFuncionarioAutenticador=${SENHA}    observacao=Teste do robô
    RETURN    ${pedido}

Vender
    [Arguments]    ${quantidade}    ${situacao}=201    ${autorizador}=${ID_GESTOR}
    ${pedido}=    Pedido De Venda    ${quantidade}    ${autorizador}
    ${resposta}=    POST    ${URL}/api/MovimentacoesEstoque/venderProduto    json=${pedido}    expected_status=any
    Deve Responder    ${resposta}    ${situacao}
    RETURN    ${resposta}

Vender Ao Mesmo Tempo
    [Documentation]    Vários caixas vendendo a mesma quantidade no mesmo instante. Devolve quantas vendas passaram.
    [Arguments]    ${quantidade}    ${caixas}
    ${pedido}=    Pedido De Venda    ${quantidade}
    ${situacoes}=    Pedir Ao Mesmo Tempo    ${URL}/api/MovimentacoesEstoque/venderProduto    ${pedido}    ${caixas}
    Log    ${situacoes}
    RETURN    ${{$situacoes.count(201)}}

Comprar
    [Documentation]    Registra a compra. O sistema dá entrada sozinho no depósito.
    [Arguments]    ${quantidade}
    ${fornecedores}=    GET    ${URL}/api/Fornecedores    expected_status=200
    VAR    ${FORNECEDOR}    ${fornecedores.json()}[0][idFornecedor]    scope=TEST
    ${agora}=    Evaluate    datetime.datetime.now().isoformat()    modules=datetime
    VAR    &{pedido}    idFornecedor=${FORNECEDOR}    idProduto=${PRODUTO}    idEstoque=${DEPOSITO}
    ...    idTipoMovimentacaoEstoque=${ENTRADA}    idFuncionarioSolicitador=${ID_GESTOR}
    ...    idFuncionarioAutenticador=${ID_GESTOR}    quantidade=${{int($quantidade)}}    data=${agora}
    ${resposta}=    POST    ${URL}/api/Compras/Compra    json=${pedido}    expected_status=201
    VAR    ${COMPRA}    ${resposta.json()}[idCompra]    scope=TEST

Mudar A Compra Para
    [Arguments]    ${quantidade}    ${situacao}=200
    ${agora}=    Evaluate    datetime.datetime.now().isoformat()    modules=datetime
    VAR    &{pedido}    idCompra=${COMPRA}    idFornecedor=${FORNECEDOR}    idProduto=${PRODUTO}
    ...    quantidade=${{int($quantidade)}}    data=${agora}
    ${resposta}=    PUT    ${URL}/api/Compras/${COMPRA}    json=${pedido}    expected_status=any
    Deve Responder    ${resposta}    ${situacao}
    RETURN    ${resposta}

Excluir A Compra
    [Arguments]    ${situacao}=200
    ${resposta}=    DELETE    ${URL}/api/Compras/${COMPRA}    expected_status=any
    Deve Responder    ${resposta}    ${situacao}
    RETURN    ${resposta}

Transferir Para A Loja
    [Documentation]    Leva do depósito para a loja.
    [Arguments]    ${quantidade}
    VAR    &{pedido}    idProduto=${PRODUTO}    idEstoqueOrigem=${DEPOSITO}    idEstoqueDestino=${LOJA}
    ...    quantidade=${{int($quantidade)}}    idFuncionarioSolicitador=${ID_GESTOR}
    ...    idFuncionarioAutenticador=${ID_GESTOR}    senhaFuncionarioAutenticador=${SENHA}
    POST    ${URL}/api/MovimentacoesEstoque/transferirProduto    json=${pedido}    expected_status=200

Criar Funcionário Do Setor
    [Arguments]    ${setor}
    VAR    &{pessoa}    nome=Teste ${setor}    setor=${setor}    email=${{str(time.time_ns())}}@teste.com    senha=${SENHA}
    POST    ${URL}/api/Funcionarios    json=${pessoa}    expected_status=201
    ${criado}=    GET    ${URL}/api/Funcionarios/email/${pessoa.email}    expected_status=200
    RETURN    ${criado.json()}[idFuncionario]

Saldo Deve Ser
    [Documentation]    Lê o que a consulta de estoque do produto mostra. Lugar que não aparece na consulta vale zero.
    [Arguments]    ${estoque}    ${esperado}
    ${resposta}=    GET    ${URL}/api/Produtos/quantPorEstoque/${PRODUTO}    expected_status=200
    ${saldo}=    Evaluate    {l["idEstoque"]: l["quantidadeFinal"] for l in $resposta.json()}.get($estoque, 0)
    ${onde}=    Set Variable If    ${estoque} == ${LOJA}    na loja    no depósito
    Should Be Equal As Integers    ${saldo}    ${esperado}
    ...    msg=O saldo ${onde} deveria ser ${esperado}, mas o sistema mostra ${saldo}.    values=False

Deve Responder
    [Arguments]    ${resposta}    ${situacao}
    ${veio}=    Set Variable If    ${resposta.status_code} < 300    aceitou    respondeu ${resposta.status_code}
    ${queria}=    Set Variable If    ${situacao} < 300    aceitar    recusar
    Should Be Equal As Integers    ${resposta.status_code}    ${situacao}
    ...    msg=O sistema deveria ${queria}, mas ${veio}: ${resposta.text}    values=False
