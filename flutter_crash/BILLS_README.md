# Tela "Contas a Pagar" - Documentação

## Funcionalidades Implementadas

### ✅ Navegação por Meses
- Abas no topo da tela com todos os meses do ano (Janeiro a Dezembro)
- O mês atual abre por padrão
- Cada aba exibe somente as contas daquele período

### ✅ Resumo de Despesas
- 3 indicadores com ícones e valores:
  - **Total de contas**: Número total de contas cadastradas
  - **Pendentes**: Contas não pagas
  - **Pagas**: Contas já pagas

### ✅ Lista de Contas (Checklist)
- Cards brancos organizados em lista
- Cada card contém:
  - Nome da conta (ex: "Internet", "Aluguel")
  - Data limite de pagamento (ex: "Vence em: 05/09/2025")
  - Checkbox redondo para marcar como paga
  - Status com mensagens e cores:
    - **Pendente** → Azul
    - **Próxima de vencer (≤ 3 dias)** → Laranja
    - **Paga** → Verde
    - **Vencida** → Vermelho
  - Botão de excluir conta

### ✅ Adicionar Nova Conta
- Botão flutuante roxo (+) no canto inferior direito
- Modal com formulário completo:
  - Nome da conta (campo obrigatório)
  - Valor (campo obrigatório)
  - Data limite (seletor de data)
  - Observações (campo opcional)
- Nova conta aparece automaticamente no mês correspondente

### ✅ Interações
- Marcar conta como paga → atualiza status, cor do card e totais
- Contas próximas do vencimento → destaque em laranja
- Excluir conta → confirmação antes de remover
- Totais recalculados automaticamente

### ✅ Layout/UI
- Estilo moderno, limpo e intuitivo
- Abas no topo para navegação entre meses
- Indicadores de totais em cards pequenos com ícones
- Cards de contas com bordas suaves e espaçamento adequado
- Botão flutuante roxo e redondo no canto inferior direito

## Arquivos Criados/Modificados

### Novos Arquivos:
- `lib/models/bill.dart` - Modelo para contas a pagar
- `lib/services/bill_service.dart` - Serviço para gerenciar contas
- `lib/screens/bills_page.dart` - Tela principal de contas a pagar
- `lib/screens/add_bill_modal.dart` - Modal para adicionar contas

### Arquivos Modificados:
- `lib/screens/home_page.dart` - Adicionado botão de acesso à nova tela

## Como Usar

1. **Acessar a tela**: Na página inicial, toque no botão "Contas a Pagar"
2. **Navegar entre meses**: Use as abas no topo da tela
3. **Adicionar conta**: Toque no botão roxo (+) no canto inferior direito
4. **Marcar como paga**: Toque no checkbox ao lado da conta
5. **Excluir conta**: Toque no ícone de lixeira no card da conta

## Estrutura de Dados

### Modelo Bill:
```dart
class Bill {
  final String id;
  final String name;
  final DateTime dueDate;
  final double amount;
  final bool isPaid;
  final DateTime? paidDate;
  final String? notes;
}
```

### Status das Contas:
- `pending`: Conta pendente (azul)
- `paid`: Conta paga (verde)
- `overdue`: Conta vencida (vermelho)
- `isNearDue`: Próxima de vencer ≤ 3 dias (laranja)

## Persistência de Dados

As contas são salvas localmente usando `SharedPreferences` e podem ser:
- Carregadas automaticamente ao abrir a tela
- Adicionadas através do modal
- Atualizadas (marcar como paga)
- Excluídas com confirmação

## Tecnologias Utilizadas

- **Flutter**: Framework principal
- **SharedPreferences**: Persistência local de dados
- **UUID**: Geração de IDs únicos
- **Intl**: Formatação de datas
- **Material Design**: Componentes de UI
