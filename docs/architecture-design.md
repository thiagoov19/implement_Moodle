# Design de Arquitetura: Moodle na AWS

## Visão Geral

Esta solução provisiona com Terraform a infraestrutura para executar o Moodle na AWS, na região us-east-1, usando o AWS Learner Lab. A arquitetura inclui uma VPC, uma subnet pública, duas subnets privadas, um Internet Gateway, uma route table pública, Security Groups, uma instância EC2 e um banco RDS PostgreSQL.

O Moodle é executado em um contêiner Docker na EC2, com Amazon Linux 2023 e tipo t3.medium. A instância fica na subnet pública e atende HTTP pela porta 80. O Moodle se conecta ao RDS PostgreSQL pela rede privada, na porta 5432, com credenciais fornecidas por variáveis de ambiente.

A infraestrutura foi organizada em módulos Terraform de networking, database e compute. O banco não tem acesso público, o SSH é restrito ao IP autorizado e o instance profile existente do Learner Lab é reutilizado, sem criar roles ou usuários IAM.

## Diagrama de Arquitetura

    Internet
       |
    Internet Gateway
       |
    VPC 10.0.0.0/16
     |-- Subnet pública 10.0.1.0/24
     |     +-- EC2 t3.medium (Docker + Moodle) - SG: portas 80 e 22
     |            |
     |            | porta 5432
     |            v
     +-- Subnets privadas 10.0.2.0/24 e 10.0.3.0/24
           +-- RDS PostgreSQL 15 db.t3.micro - SG: 5432 somente do SG da EC2

Fluxo de acesso: Internet → Internet Gateway → EC2 (porta 80) → RDS (porta 5432).

## Decisões de Design

| Componente | Escolha | Justificativa |
|---|---|---|
| Tipo de instância EC2 | t3.medium | Recursos adequados para Moodle, Apache e PHP em Docker, conforme o desafio. |
| Engine do banco de dados | RDS PostgreSQL 15 | Compatível com o ambiente Docker local e gerenciada pela AWS. |
| Classe da instância RDS | db.t3.micro | Baixo custo e suficiente para estudo e demonstração. |
| AMI da EC2 | Amazon Linux 2023 | Imagem mantida pela AWS, com Docker via dnf. |
| Topologia de rede | 1 subnet pública + 2 privadas | EC2 pública para HTTP e SSH; RDS privado; duas AZs exigidas pelo subnet group. |
| Acesso IAM na EC2 | LabInstanceProfile via data source | O Learner Lab não permite criar IAM. |

## Componentes

### VPC

CIDR 10.0.0.0/16 na região us-east-1, com DNS hostnames habilitado.

### Subnets

| Subnet | Tipo | CIDR | Uso |
|---|---|---|---|
| Pública | Pública | 10.0.1.0/24 | EC2 com Moodle |
| Privada 1 | Privada | 10.0.2.0/24 | Subnet group do RDS |
| Privada 2 | Privada | 10.0.3.0/24 | Subnet group do RDS, outra AZ |

### Internet Gateway e Route Table

O Internet Gateway é anexado à VPC. A route table pública envia 0.0.0.0/0 para o IGW e está associada à subnet pública. As subnets privadas não têm rota para a internet.

### Security Group — EC2

Entrada: porta 80 aberta e porta 22 restrita ao CIDR do administrador. Saída: todo o tráfego liberado.

### Security Group — RDS

Entrada: apenas porta 5432/TCP, com origem no Security Group da EC2.

### Instância EC2

t3.medium, Amazon Linux 2023, subnet pública, key pair moodle-challenge-key e LabInstanceProfile. O user_data.sh instala Docker, Git, Compose e Buildx, clona o repositório, cria o .env com os dados do RDS e sobe o Moodle com Docker Compose.

### RDS PostgreSQL

PostgreSQL 15, db.t3.micro, banco e usuário moodle, em DB subnet group com subnets privadas, sem acesso público. A senha vem de variável sensível do Terraform.

## Segurança

- **Isolamento de rede:** o RDS fica em subnets privadas e não é publicamente acessível.
- **Security Groups:** o banco só aceita a porta 5432 vinda do SG da EC2.
- **Credenciais:** a senha é variável sensível do Terraform, sem hardcode; tfvars e state não são versionados.
- **SSH:** a porta 22 é restrita ao CIDR do administrador.
- **IAM:** usa o LabInstanceProfile via data source, sem criar roles ou usuários.

## Escalabilidade

O Learner Lab limita a solução a uma EC2 em uma AZ e um RDS pequeno sem Multi-AZ, o que gera ponto único de falha.

Em produção, a evolução seria: Application Load Balancer, Auto Scaling Group em várias AZs, RDS Multi-AZ com réplicas de leitura, EFS para os arquivos do Moodle e cache gerenciado.

No Terraform, isso exigiria recursos de load balancer, launch template, Auto Scaling Group e EFS, além de multi_az no RDS e subnets em mais AZs.

## Custo Estimado

Estimativa aproximada para us-east-1, 730 horas por mês.

| Serviço | Tipo/Configuração | Custo estimado (USD/mês) |
|---|---|---|
| EC2 | t3.medium, On-Demand, 730h | 30 |
| RDS PostgreSQL | db.t3.micro, 20 GB SSD, 730h | 15 |
| Armazenamento EBS (EC2) | 8 GB gp3 | 1 |
| Transferência de dados | 10 GB de saída | 1 |
| **Total estimado** | | **47** |

> Referência: [AWS Pricing Calculator](https://calculator.aws/)
