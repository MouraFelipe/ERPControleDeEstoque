using System;

namespace ApiControleEstoque.Models.ViewModels
{
    public class MovimentacoesEstoqueViewModel
    {
        public long IdMovimentacaoEstoque { get; set; }
        public decimal Quantidade { get; set; }
        public DateTime DataMovimentacao { get; set; }
        public string TipoMovimentacao { get; set; } = string.Empty;
        public string ProdutoNome { get; set; } = string.Empty;
        public string EstoqueNome { get; set; } = string.Empty;
        public string TipoEstoqueNome { get; set; } = string.Empty;

        public string FuncionarioSolicitador { get; set; } = string.Empty;
        public string FuncionarioAutenticador { get; set; } = string.Empty;
        public string Observacao { get; set; } = string.Empty;
    }
}
