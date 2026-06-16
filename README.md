# Geographic Risk Loans API

## Visão Geral

Este projeto implementa uma API para registro de empréstimos com validação de risco de concentração geográfica.

O objetivo é garantir que a carteira de empréstimos não fique excessivamente concentrada em um único estado brasileiro.

### Regras de Concentração

* Qualquer estado pode representar no máximo **10%** do valor total da carteira.
* O estado de **São Paulo (SP)** pode representar no máximo **20%** do valor total da carteira.
* Um novo empréstimo não pode ser criado caso sua inclusão viole essas regras.

---

## Arquitetura da Solução

A aplicação foi estruturada com responsabilidades bem definidas:

```txt
app/
├── controllers/
│   └── loans_controller.rb

├── models/
│   └── loan.rb

├── services/
│   └── loans/
│       └── concentration_validator.rb
```

### Responsabilidades

#### Loan

Responsável por:

* Persistência dos dados
* Validações básicas
* Normalização da UF

#### ConcentrationValidator

Responsável por:

* Calcular a concentração por estado
* Aplicar as regras de negócio
* Informar se um empréstimo pode ou não ser criado

#### LoansController

Responsável por:

* Receber requisições HTTP
* Acionar as regras de negócio
* Retornar respostas da API

---

## Decisões Técnicas

### Ruby on Rails API

Escolhido pela produtividade, simplicidade de desenvolvimento e facilidade para construção de APIs REST.

### ActiveRecord

Utilizado para modelagem e persistência dos dados.

### SQLite

Utilizado pela simplicidade de configuração e por ser suficiente para o escopo do desafio.

### Service Object

A regra principal de negócio foi isolada em:

```txt
Loans::ConcentrationValidator
```

Essa decisão evita acoplamento entre controller, model e regras de negócio, além de facilitar testes e futuras evoluções.

---

## Premissas Consideradas

### Carteira Inicial

Foi considerada a seguinte premissa:

> Quando a carteira estiver vazia, o primeiro empréstimo poderá ser criado.

Sem essa premissa, qualquer primeiro empréstimo representaria 100% da carteira, impossibilitando o início da operação.

Após o primeiro empréstimo, as regras de concentração passam a ser aplicadas normalmente.

---

## Requisitos do Sistema

### Ruby Version

```bash
ruby 3.3.5
```

### Framework

```bash
Rails 8.1
```

### Banco de Dados

```bash
SQLite
```

---

## Dependências Principais

### Aplicação

* Ruby on Rails
* ActiveRecord
* SQLite

### Testes

* rspec-rails
* factory_bot_rails
* shoulda-matchers

---

## Configuração do Ambiente

Instalar as dependências:

```bash
bundle install
```

---

## Criação do Banco de Dados

```bash
rails db:create
```

---

## Inicialização do Banco de Dados

```bash
rails db:migrate
```

---

## Executando a Aplicação

```bash
rails server
```

A API ficará disponível em:

```txt
http://localhost:3000
```

---

## Exemplo de Utilização

### Criar Empréstimo

```http
POST /loans
```

Payload:

```json
{
  "loan": {
    "amount": 1000,
    "state": "SP"
  }
}
```

Resposta de sucesso:

```http
201 Created
```

Resposta de erro:

```http
422 Unprocessable Content
```

Exemplo:

```json
{
  "error": "Loan rejected: SP would exceed the allowed concentration limit"
}
```

---

## Testes Automatizados

Executar toda a suíte de testes:

```bash
bundle exec rspec
```

Os testes cobrem:

* Validações do model Loan
* Regras de negócio do ConcentrationValidator
* Fluxo completo da API

---

## O Que Eu Evoluiria Com Mais Tempo

### Novas Regras de Risco

Suportar novos tipos de concentração:

* Por região
* Por produto
* Por segmento de cliente

### Banco de Produção

Substituir SQLite por PostgreSQL em ambiente produtivo.

---

## Trade-offs e Limitações

A solução prioriza:

* Simplicidade
* Clareza
* Facilidade de manutenção

Ao invés de arquiteturas mais complexas.

O objetivo foi resolver o problema proposto de forma pragmática, mantendo a regra de negócio central isolada, testável e fácil de evoluir.
