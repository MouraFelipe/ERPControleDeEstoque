using ApiControleEstoque.Models;
using ApiControleEstoque.Repository;
using System;
using System.Threading.Tasks;

class Program {
    static async Task Main() {
        var users = await FuncionariosRepository.GetAllFuncionariosAsync();
        foreach(var u in users) {
             Console.WriteLine($"{u.IdFuncionario} | {u.Nome} | {u.Email} | {u.Setor}");
        }
    }
}
