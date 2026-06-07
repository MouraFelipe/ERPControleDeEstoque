namespace ApiControleEstoque.Models.ViewModels
{
    public class ProdutoEstoqueQuantidadeViewModel
    {
        public long IdEstoque { get; set; }
        public string EstoqueNome { get; set; } = string.Empty;
        public int QuantidadeFinal { get; set; }
    }
}
