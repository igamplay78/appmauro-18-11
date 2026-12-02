<?php
header('Content-Type: application/json');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$vendedor = (int) ($dados['vendedor_id'] ?? 0);
$producao = (int) ($dados['producao_id'] ?? 0);
$quantidade = (int) ($dados['quantidade'] ?? 0);

if ($quantidade <= 0) {
    http_response_code(400);
    echo json_encode(["erro" => "Quantidade deve ser maior que zero!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT perfil FROM usuarios WHERE id = ?");
    $comandoSQL->execute([$vendedor]);

    if ($comandoSQL->fetchColumn() != 2) {
        http_response_code(403);
        echo json_encode(["erro" => "Apenas vendedores podem comprar!"]);
        exit;
    }

    $conexao->beginTransaction();

    $comandoSQL = $conexao->prepare("UPDATE producoes SET estoque = estoque - ? WHERE id = ? AND estoque >= ?");
    $comandoSQL->execute([$quantidade, $producao, $quantidade]);

    if ($comandoSQL->rowCount() == 0) {
        $conexao->rollBack();
        http_response_code(409);
        echo json_encode(["erro" => "Estoque insuficiente!"]);
        exit;
    }

    $comissao = (float) $conexao->query("SELECT comissao FROM configuracao WHERE id = 1")->fetchColumn();

    $comandoSQL = $conexao->prepare("SELECT valor_unitario FROM producoes WHERE id = ?");
    $comandoSQL->execute([$producao]);
    $valor = (float) $comandoSQL->fetchColumn();

    $comandoSQL = $conexao->prepare("INSERT INTO vendas (producao_id, vendedor_id, quantidade, valor_unitario, comissao) VALUES (?, ?, ?, ?, ?)");
    $comandoSQL->execute([$producao, $vendedor, $quantidade, $valor, $comissao]);

    $conexao->commit();

    $total = $quantidade * $valor;
    http_response_code(201);
    echo json_encode([
        "quantidade" => $quantidade,
        "valor" => $valor,
        "total" => $total,
        "comissao" => $comissao,
        "valor_comissao" => $total * $comissao / 100
    ]);
} catch (PDOException $e) {
    if (isset($conexao) && $conexao->inTransaction()) {
        $conexao->rollBack();
    }
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao comprar!"]);
}
?>
