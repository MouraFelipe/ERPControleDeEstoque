using System.ComponentModel.DataAnnotations;

namespace ApiControleEstoque.Models
{
    public class PesquisaPadrao
    {
        [Required(ErrorMessage = "O termo de pesquisa é obrigatório.")]
        public string Query { get; set; } = string.Empty;
    }

    public class PesquisaDescricaoCodBarra
    {
        public string Descricao { get; set; } = string.Empty;
        public string CodBarra { get; set; } = string.Empty;
    }

    public class PesquisaFuncionario
    {
        
            [Required(ErrorMessage = "O termo de pesquisa é obrigatório.")]
            public string query { get; set; } = string.Empty;
        
    }

    public class FiltroParaCompra
    {
        public DateTime? DataInicio { get; set; }
        public DateTime? DataFim { get; set; }
        public int? QuantidadeMin { get; set; }
        public long? IdProduto { get; set; }
        public long? IdFornecedor { get; set; }
        public String? BuscaTextual { get; set; }
    }

    public class SolicitacaoCompra
    {
        [Required(ErrorMessage = "O Fornecedor é obrigatório.")]
        public long IdFornecedor { get; set; }

        [Required(ErrorMessage = "O Produto é obrigatório.")]
        public long IdProduto { get; set; }

        [Required(ErrorMessage = "O Funcionário é obrigatório.")]
        public long IdFuncionarioSolicitador { get; set; }

        [Required(ErrorMessage = "O Funcionário autenticador é obrigatório.")]
        public long IdFuncionarioAutenticador { get; set; }

        [Required(ErrorMessage = "O Estoque é obrigatório.")]
        public long IdEstoque { get; set; }

        [Required(ErrorMessage = "O Tipo de Movimentação é obrigatório.")]
        public long IdTipoMovimentacaoEstoque { get; set; }

        [Required(ErrorMessage = "A Quantidade é obrigatória.")]
        [Range(1, int.MaxValue, ErrorMessage = "A Quantidade deve ser maior que zero.")]
        public int Quantidade { get; set; }

        [Required(ErrorMessage = "A Data é obrigatória.")]
        public DateTime Data { get; set; }
    }

    public class LoginRequest
    {
        [Required(ErrorMessage = "O Email do Funcionário é obrigatório.")]

        public string Email { get; set; } = string.Empty;

        [Required(ErrorMessage = "A Senha é obrigatória.")]
        public string Senha { get; set; } = string.Empty;
    }

    public class AlterarSenhaRequest
    {
        [Required(ErrorMessage = "O ID do Funcionário é obrigatório.")]
        [Range(1, long.MaxValue, ErrorMessage = "ID inválido. O ID deve ser maior que zero.")]
        public long IdFuncionario { get; set; }

        [Required(ErrorMessage = "O E-mail é obrigatório para confirmar identidade.")]
        public string Email { get; set; } = string.Empty;

        [Required(ErrorMessage = "A Senha atual é obrigatória.")]
        public string SenhaAtual { get; set; } = string.Empty;

        [Required(ErrorMessage = "A Nova Senha é obrigatória.")]
        public string NovaSenha { get; set; } = string.Empty;
    }

    public class PesquisaEstoque
    {
        [Required(ErrorMessage = "A query é obrigatório.")]

        public string query { get; set; } = string.Empty;

        [Required(ErrorMessage = "O tipo de pesqusia é obrigatório.")]

        public string tipo { get; set; } = string.Empty;
    }

    public class FiltroParaMovimentacaoEstoque
    {
        public long?     IdEstoque          { get; set; }
        public long?     IdProduto          { get; set; }
        public int?      IdTipoMovimentacaoEstoque { get; set; }
        public DateTime? DataInicio         { get; set; }
        public DateTime? DataFim            { get; set; }
    }

    public class TransferenciaEstoqueRequest
    {
        [Required(ErrorMessage = "O Produto é obrigatório.")]
        public long IdProduto { get; set; }

        [Required(ErrorMessage = "O Estoque de Origem é obrigatório.")]
        public long IdEstoqueOrigem { get; set; }

        [Required(ErrorMessage = "O Estoque de Destino é obrigatório.")]
        public long IdEstoqueDestino { get; set; }

        [Required(ErrorMessage = "A Quantidade é obrigatória.")]
        public int Quantidade { get; set; }

        public long IdFuncionarioSolicitador { get; set; }
        public long IdFuncionarioAutenticador { get; set; }
        public string SenhaFuncionarioAutenticador { get; set; } = string.Empty;
        public string Observacao { get; set; } = string.Empty;
    }

    public class MovimentacaoProdutoRequest
    {
        [Required(ErrorMessage = "O Produto é obrigatório.")]
        public long IdProduto { get; set; }

        [Required(ErrorMessage = "O Estoque é obrigatório.")]
        public long IdEstoque { get; set; }

        [Required(ErrorMessage = "A Quantidade é obrigatória.")]
        public int Quantidade { get; set; }

        public long IdFuncionarioSolicitador { get; set; }
        public long IdFuncionarioAutenticador { get; set; }
        public string SenhaFuncionarioAutenticador { get; set; } = string.Empty;
        
        public string? Observacao { get; set; }
    }
}
