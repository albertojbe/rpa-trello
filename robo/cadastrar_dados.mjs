// Carga inicial do quadro "Projeto RPA" usando a API local do Trello app.
// Uso: node cadastrar_dados.mjs   (com o app rodando em http://localhost:3000)
// O script é idempotente: ele limpa o banco antes de criar o quadro.

const BASE = process.env.APP_URL || 'http://localhost:3000';

async function api(path, options = {}) {
  const response = await fetch(`${BASE}/api${path}`, {
    headers: { Accept: 'application/json', 'Content-Type': 'application/json', ...(options.headers || {}) },
    ...options,
  });
  if (!response.ok) {
    throw new Error(`${options.method || 'GET'} ${path} falhou: ${response.status} ${await response.text()}`);
  }
  return response.status === 204 ? null : response.json();
}

const post = (path, body) => api(path, { method: 'POST', body: JSON.stringify(body) });
const patch = (path, body) => api(path, { method: 'PATCH', body: JSON.stringify(body) });

await post('/reset');

const board = await post('/boards', { name: 'Projeto RPA' });
const nomesDasListas = ['A fazer', 'Fazendo', 'Feito'];
const listas = [];
for (const [indice, nome] of nomesDasListas.entries()) {
  listas.push(await post('/lists', { boardId: board.id, name: nome, order: indice }));
}

const cartoes = [
  { lista: 0, nome: 'Revisão do relatório', descricao: 'Conferir os número e os gráficos antes da entrega.', prazo: '2026-12-21' },
  { lista: 0, nome: 'Levantar requisitos', descricao: 'Entrevistar as áreas envolvidas.' },
  { lista: 0, nome: 'Documentar o processo', descricao: 'Escrever o passo a passo do fluxo de exportação.' },
  { lista: 1, nome: 'Modelar o banco', descricao: 'Diagrama entidade-relacionamento das tabelas.' },
  { lista: 1, nome: 'Configurar o ambiente', descricao: 'Instalar Node.js, Python e o RPA Framework.' },
  { lista: 1, nome: 'Revisar a interface', descricao: 'Ajustar os textos e os rótulos dos campos.' },
  { lista: 2, nome: 'Criar o repositório', descricao: 'Repositório inicial com o código do projeto.', concluido: true },
  { lista: 2, nome: 'Instalar as dependências', descricao: 'npm install e pip install rpaframework.', concluido: true },
  { lista: 2, nome: 'Validar o protótipo', descricao: 'Validar o fluxo completo com o usuário.' },
];

for (const [indice, cartao] of cartoes.entries()) {
  const lista = listas[cartao.lista];
  const criado = await post('/cards', {
    boardId: board.id,
    listId: lista.id,
    name: cartao.nome,
    description: cartao.descricao,
    order: indice,
  });
  // A rota POST do app zera a descrição; gravamos os campos extra com PATCH.
  await patch(`/cards/${criado.id}`, {
    description: cartao.descricao,
    ...(cartao.prazo ? { deadline: cartao.prazo } : {}),
    ...(cartao.concluido ? { completed: true } : {}),
  });
}

const [boards, lists, cards] = await Promise.all([
  api('/boards'),
  api('/lists'),
  api('/cards'),
]);
console.log(`Quadro: ${boards.map((b) => b.name).join(', ')}`);
console.log(`Listas: ${lists.map((l) => l.name).join(', ')}`);
console.log(`Cartões: ${cards.length} (${cards.filter((c) => c.completed).length} concluídos)`);
