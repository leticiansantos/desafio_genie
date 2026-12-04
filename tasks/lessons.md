
## 03/12/2026 · Correções pedidas no teste da jornada

- **Elemento que ainda não existe:** um botão que decide o destino na hora de desenhar a tela ("o chat existe?") erra quando o alvo é desenhado depois dele. Regra: resolver o destino no clique.
- **Limite que tranca a pessoa:** a missão só conclui com o quiz certo, então o limite de 3 tentativas impedia concluir. Regra: nenhum limite pode impedir de concluir uma etapa obrigatória; testar o caminho do erro, não só o do acerto.
- **Data simulada:** o contexto carrega o /api/me uma vez, e trocar só o endereço não recarrega os dados. Regra: mudança de data simulada recarrega a página, com botão de confirmar (o seletor nativo dispara change a cada dígito).
- **Testar como a pessoa testa:** errar de propósito, voltar, trocar a data. Incluir esses caminhos no roteiro de verificação.

## 04/12/2026 · Instalação no cliente pelo workspace

- **Quem instala não tem máquina preparada:** a correção foi "instalar pelo workspace, sem rodar nada local". Regra: qualquer entrega para cliente precisa de um caminho 100% dentro do Databricks (Git folder ou zip importado + notebook); CLI e Node locais ficam só para SAs.
- **Testar o caminho real do cliente, não um substituto:** o import de zip pela API (`--format AUTO`/`DBC`) perde os arquivos, mas o Import da tela preserva tudo. Regra: validar pela mesma tela que o cliente vai usar antes de concluir que algo não funciona.
- **Deploy de bundle pela tela só em Git folder, e o CLI não roda dentro de notebook:** para zip, a instalação precisa ser um notebook com chamadas REST (o SDK do serverless é antigo, sem `w.genie`).
- **Arquivo recém-gravado em /Workspace demora a aparecer na API:** antes do deploy do app, esperar os arquivos ficarem visíveis.
