# HidroSmart — Java + Oracle Database

Projeto acadêmico de Gestão Inteligente de Água. **Banco: Oracle Database**, não MySQL. Frontend em HTML/CSS/JavaScript; backend Java com `HttpServer` do JDK e JDBC Oracle; 13 tabelas, 5 views, 2 triggers e dados fictícios. A API executa consultas reais ao Oracle. **Não precisa instalar Maven.**

## 1. O que é necessário

- **JDK 21 ou superior** (`java -version` e `javac -version`). O Java 24 também funciona.
- **Oracle Database Free/XE ou Oracle Database na Oracle Cloud** com um serviço/PDB acessível. Não basta ter uma conta Oracle: é necessário criar a instância e um usuário/schema.
- **Driver JDBC oficial `ojdbc11.jar`** na pasta `lib/`. Baixe no [site oficial Oracle JDBC](https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html). O driver não está incluído no ZIP.
- **Oracle SQL Developer ou SQLcl** para executar os scripts SQL.

## 2. Preparar o banco Oracle

Conecte-se ao serviço de seu Oracle Database usando um usuário administrador e crie um usuário exclusivo para o projeto. Exemplo **para Oracle Database Free local**, em que o serviço costuma ser `FREEPDB1` (na nuvem, use o serviço real fornecido pela Oracle):

```sql
CREATE USER HIDROSMART IDENTIFIED BY "ESCOLHA_UMA_SENHA_FORTE";
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE TRIGGER, CREATE SEQUENCE TO HIDROSMART;
ALTER USER HIDROSMART QUOTA UNLIMITED ON USERS;
```

A criação de usuários e quotas depende dos privilégios e da configuração da instância. Em Autonomous Database, use os procedimentos e credenciais da instância fornecidos pelo OCI. **Não use uma senha de exemplo no projeto real.**

Conecte-se como `HIDROSMART` e execute, **uma única vez e nessa ordem**:

1. `database/01_schema_oracle.sql` — 13 tabelas, índices, views e triggers. O `/` após os triggers é separador de comandos do SQL Developer/SQLcl.
2. `database/02_dados_demonstracao.sql` — registros fictícios de 2026, com 7 hidrômetros, 2.128 leituras diárias e 5 alertas **cadastrados**, não detectados automaticamente.
3. `database/03_verificacao.sql` — consultas de verificação.

**Importante:** esses scripts são para um **schema vazio**. Não execute novamente em um schema que já contenha tabelas, para evitar erros ou duplicação. Os dados são de demonstração, não uma reprodução das 160.475 leituras horárias descritas em versões anteriores do relatório.

## 3. Iniciar no Windows (sem Maven)

Extraia o ZIP. Coloque `ojdbc11.jar` em `lib/` e abra o **PowerShell** dentro da pasta do projeto.

Defina as variáveis de ambiente para esta sessão (a senha fica somente na sua sessão local):

```powershell
$env:ORACLE_URL="jdbc:oracle:thin:@localhost:1521/FREEPDB1"
$env:ORACLE_USER="HIDROSMART"
$env:ORACLE_PASSWORD="SUA_SENHA_REAL"
.\INICIAR_WINDOWS.bat
```

Na Oracle Cloud, substitua a URL pelo endereço de conexão da instância. **Autonomous Database com mTLS** pode exigir wallet, configurações adicionais do driver e outra URL. Esse procedimento não configura a nuvem automaticamente.

Acesse:

- `http://localhost:8080/api/health` — deve responder `{"status":"ok","database":"Oracle conectado"}`.
- `http://localhost:8080` — site HidroSmart.

Se a porta 8080 estiver ocupada, configure `$env:PORT="8081"` antes de iniciar.

## 4. API Java

| Rota GET | Resultado |
|---|---|
| `/api/health` | Verifica conexão Oracle |
| `/api/dashboard?dias=30` | Indicadores, custos, consumo por setor e série diária |
| `/api/setores` | Setores e hidrômetros |
| `/api/alertas` | Alertas registrados e variação percentual |
| `/api/historico` | Consumo mensal por setor |
| `/api/balanco` | Entrada, saída e perda estimada |
| `/api/metas` | Meta mensal e consumo realizado |

Os filtros 7, 30, 90, 180 e 365 dias têm como referência **31/10/2026**, data final da simulação. O custo é uma **estimativa** baseada na tarifa fictícia cadastrada. O mapa da rede é **esquemático**, não uma planta hidráulica real. Não há autenticação implementada; a tabela de usuários existe no modelo, mas não foi ativada no backend. Não exponha este servidor de demonstração diretamente à internet.

## 5. GitHub

Envie `src/`, `web/`, `database/`, `README.md`, `.gitignore` e `INICIAR_WINDOWS.bat`. A pasta `lib/` contém instruções para o driver, mas **não envie `ojdbc11.jar`**, arquivos de wallet, credenciais ou senhas. O `.gitignore` exclui `lib/*.jar`, `build/` e `.env`. O GitHub **não executa** Java nem hospeda o Oracle Database; a aplicação só funciona onde o Java e o banco estiverem configurados.

## 6. O que foi e não foi testado

- **Verificado:** compilação do backend com `javac` e sintaxe do JavaScript com `node --check`.
- **Não verificado neste ambiente:** conexão real ao Oracle Database, execução dos scripts, integridade dos dados após inserção, comportamento de todas as consultas e funcionamento do site conectado. Execute `03_verificacao.sql` e `/api/health` no seu computador.
- Os alertas são **inseridos como cenários fictícios**. Os triggers apenas validam hidrômetros ativos e registram data de resolução; eles **não** detectam automaticamente consumo anormal.

## Versão 2 — sensores e rede
Nova entidade HISTORICO_HIDROMETRO (1:N com HIDROMETRO). Para banco novo use 01, 02 e 03. Para banco já criado com a versão anterior, execute apenas 04_migracao_v2.sql e depois 03. Não execute 04 em banco novo. Avisos e mapa consultam /api/sensores e /api/sensor-historico?codigo=H020. A planta é fixa e esquemática; cores vêm do banco. Eventos e datas são fictícios, com referência em 31/10/2026. A falha de comunicação é cadastrada, não detectada em tempo real; leituras continuam diárias, não a cada cinco minutos. Não há simulador contínuo nem integração física. Atualize o DER para 13 entidades.

## Versão final — planta hidráulica vetorial
A planta é desenhada em SVG no frontend, sem imagem de fundo, mobiliário ou máquinas. Os sete pontos correspondem aos códigos do banco demonstrativo. A rede potável é a única usada pelos hidrômetros cadastrados; não são inventadas medições de pressão, extensão ou redes de reúso. Os traçados e posições são ilustrativos e fixos para esta unidade; os estados, destaques e fichas são consultados no Oracle. A aba Avisos permite pesquisa por setor ou código, sem acentos, e filtros por setor, tipo e gravidade. Nenhuma migração adicional para quem já tem V2/V3. A última leitura é volume diário, não vazão instantânea.
