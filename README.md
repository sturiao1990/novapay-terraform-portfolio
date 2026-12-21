# NovaPay — Legado para Terraform e Correções em Código na AWS conduzidos com Agentes de IA

**Função:** Cloud & DevOps Engineer · **Tipo:** projeto prático baseado em um cenário real de fintech

Uma plataforma de pagamentos implantada na minha própria conta AWS, num projeto baseado em um cenário real de fintech.
O servidor legado de pagamentos, o firewall dele e um disco só existiam no console. Eu trouxe os três para o Terraform
sem recriar nem reiniciar nada, e depois corrigi os riscos de segurança por código revisado, dirigindo um time de
agentes de IA (Claude Code).

![Arquitetura da solução](architecture.png)

## O problema
A regra do líder de engenharia: "Se não está em código, não existe." Uma auditoria anterior tinha encontrado três
recursos criados à mão (um servidor EC2 de pagamentos que paga os lojistas toda noite, o security group dele e um disco
EBS de 30 GB), o SSH (22) e uma página de admin antiga (8081) abertos para a internet, e recibos de clientes que
qualquer pessoa com o link conseguia ler. O núcleo serverless já vivia numa stack do CloudFormation de outro time.

## O que eu fiz (dirigindo agentes de IA)
- Transformei a nota do líder num arquivo de spec e em regras do time que os agentes seguem (`CLAUDE.md`): toda mudança
  é um plano do Terraform aprovado por um humano; importar, nunca recriar; state num bucket S3 com versões; nenhuma
  região escrita no código.
- Preparei o Terraform com um backend remoto no S3, configurado no `terraform init`, sem nada da conta no código.
- Peguei a armadilha: o primeiro plano queria criar 3 recursos que já existiam (um segundo servidor de pagamentos).
- Pedi a um agente `terraform-engineer` import blocks e a correção do código (nunca do servidor) até o plano só
  importar, apliquei esse plano salvo e cheguei no "No changes"; um agente `cloud-engineer` confirmou o mesmo servidor,
  nunca substituído.
- Corrigi pelo código: fechei as portas 22 e 8081 (no lugar, sem reiniciar) e importei e liguei o public-access block
  do bucket de recibos sem tirar o bucket do CloudFormation, que é o dono dele.
- Salvei o procedimento como uma skill do Claude Code (`/tf-change`), provei numa segunda mudança e entreguei a
  correção, a skill e essa mudança como um pull request que eu revisei e aprovei.

## Resultados
| Resultado | Evidência |
|---|---|
| 3 recursos feitos à mão importados: 0 criados, 0 destruídos, servidor nunca reiniciado | `Plan: 3 to import, 0 to add` · o mesmo id da instância |
| Código e nuvem em sincronia | `No changes. Your infrastructure matches the configuration.` |
| SSH e porta de admin fechados, recibos bloqueados para leitura pública | `0 to add, 2 to change, 0 to destroy` · link de recibo `AccessDenied` |
| Status de segurança de vermelho para verde, plataforma ainda recebendo pagamentos | página de status · um pagamento de teste novo |
| Um procedimento de mudança que se repete | skill `/tf-change` + uma segunda mudança seguindo a skill |

## Evidências
| O que mostra | Print |
|---|---|
| A armadilha: um plano para criar recursos que já existem | ![armadilha](01-evidencia1.png) |
| Os import blocks | ![imports](02-evidencia2.png) |
| "No changes" | ![no changes](03-evidencia3.png) |
| O plano da correção e a minha aprovação | ![plano da correção](04-evidencia4.png) |
| Recibos recusados, segurança verde | ![resultado](05-evidencia5-B.png) |
| A skill e o pull request | ![pr](06-evidencia6.png) |

## O código
`infra/` (os recursos legados com os import blocks deles, o public-access block dos recibos, o backend sem região) e
`.claude/skills/tf-change/SKILL.md`. Os ids dos recursos foram trocados por exemplos.

## O que eu aprendi
- Ler com atenção o PLAN do Terraform antes de aprovar.
- Por conta de custos desnecessários, cuidar ao importar um recurso para que ele não seja duplicado desnecessariamente.
- Planos bem traçados, pedidos feitos com cuidado vao te gerar uma skill. É importante para velocidade e segurança na entrega

## Tecnologias
Terraform · AWS (EC2, EBS, security groups da VPC, S3, CloudFormation) · Claude Code · agentes de IA · Git/GitHub

---
André Sturião · www.linkedin.com/in/andre-sturiao

Construído na prática durante o AI Agents Bootcamp (The Cloud Bootcamp).
