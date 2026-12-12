-- Roda uma única vez, quando o banco nasce vazio, como o usuário admin.

-- 1. Lê as senhas das variáveis de ambiente do container (vieram do .env via compose).
--    \getenv é um comando do psql: guarda a variável AIRBYTE_WRITER_PASSWORD em :airbyte_pw
\getenv airbyte_pw  AIRBYTE_WRITER_PASSWORD
\getenv dbt_pw      DBT_RUNNER_PASSWORD
--\getenv ml_pw       ML_RUNNER_PASSWORD
\getenv superset_pw SUPERSET_READER_PASSWORD

--Nesse projeto o dbt usa o postgrees

--O init.sql prepara a casa antes de os dados chegarem.
-- Nenhum dado passa por ele. Ele faz três coisas, na ordem do arquivo:
--Constrói as salas: create schema cria bronze, silver, gold e ml.
--Cadastra as pessoas: create role cria um usuário para cada ferramenta, com senha.
--Entrega as chaves: grant diz em qual sala cada pessoa entra e o que pode fazer lá.

-- 2. Criação dos Schemas (uma "pasta" por camada)
create schema bronze;
create schema silver;
create schema gold;


-- 3. Criação dos Papéis. :'airbyte_pw' cola a senha entre aspas, sem ela aparecer no arquivo.
create role airbyte_writer login password :'airbyte_pw';
create role dbt_runner login password :'dbt_pw';

create role superset_reader login password :'superset_pw';

--4. Criação das Permissoes
--airbyte_write: entra na bronze e cria tabelas nela
grant usage, create on schema bronze to airbyte_writer;
-- o Airbyte também cria um schema só dele (airbyte_internal)
grant create on database ar_sp to airbyte_writer;
--dbt_runner: cria tabelas na silver e na gold
grant usage, create on schema silver to dbt_runner;
grant usage, create on schema gold to dbt_runner;

-- SE TEM CREATE O USAGE TEM VIRGULA
-- dbt_runner: entra na bronze para ler
grant usage  on schema bronze to dbt_runner;
-- superset_reader: entra na gold para ler
grant usage on schema gold to superset_reader;

-- 5. Leitura das tabelas que ainda vão ser criadas
-- tudo que o airbyte_writer criar na bronze, o dbt_runner pode ler
alter default privileges for role airbyte_writer in schema bronze
  grant select on tables to dbt_runner;

-- tudo que o dbt_runner criar na gold, o superset_reader pode ler
alter default privileges for role dbt_runner in schema gold
  grant select on tables to superset_reader;