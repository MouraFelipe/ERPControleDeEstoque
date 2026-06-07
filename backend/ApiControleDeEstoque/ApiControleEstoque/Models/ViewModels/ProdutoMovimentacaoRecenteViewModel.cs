using System;

namespace ApiControleEstoque.Models.ViewModels
{
    public class ProdutoMovimentacaoRecenteViewModel
    {
        public long IdMovimentacaoEstoque { get; set; }
        public int Quantidade { get; set; }
        public DateTime DataHora { get; set; }
        public string TipoMovimentacao { get; set; } = string.Empty;
        public string EstoqueNome { get; set; } = string.Empty;
        public string SolicitadorNome { get; set; } = string.Empty;
        public string? AutenticadorNome { get; set; }
    }
}
