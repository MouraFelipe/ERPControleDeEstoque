using System.ComponentModel.DataAnnotations;

namespace ApiControleEstoque.Models
{
    public class TiposEstoque
    {
        public long IdTipoEstoque { get; set; }

        [Required(ErrorMessage = "A Descrição é obrigatória.")]
        [MaxLength(35, ErrorMessage = "A Descrição não pode ultrapassar 35 caracteres.")]
        public string Descricao { get; set; } = string.Empty;
    }
}
