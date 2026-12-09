# Projeto 02 — Provisionamento de Infraestrutura com Vagrant, Ansible e Docker

Projeto desenvolvido para a disciplina de **Administração de Sistemas Abertos** do curso Superior de Tecnologia em Redes de Computadores do **Instituto Federal da Paraíba (IFPB) — Campus João Pessoa** (Período **2026.2**), ministrada pelo **Prof. Leonidas Lima**.

## Integrantes

| Nome | Matrícula |
| :--- | :--- |
| **Samuel** | `20251380002` |
| **Vinícius** | `20251380032` |

---

## Arquitetura da Solução

O projeto automatiza o provisionamento completo de uma máquina virtual Linux e a implantação de uma aplicação **WordPress** atrás de um proxy reverso **Nginx** operando em Camada 4 (TCP):

```text
+-------------------------------------------------------------------------+
| Host (VirtualBox)                                                       |
|                                                                         |
|   [http://192.168.56.122:8080](http://192.168.56.122:8080)                                            |
|              |                                                          |
|              v                                                          |
|   +-----------------------------------------------------------------+   |
|   | VM: samuel.vinicius (Debian Bookworm | 192.168.56.122)          |   |
|   |                                                                 |   |
|   |   +---------------------------------------------------------+   |   |
|   |   | Docker Network: wordpress (bridge)                      |   |   |
|   |   |                                                         |   |   |
|   |   |   [ webproxy ] ---- TCP/80 ----> [ webserver ]          |   |   |
|   |   |   Nginx (Stream)                 WordPress (Apache/PHP) |   |   |
|   |   |   Porta 8080:8080                     |         |       |   |   |
|   |   |                                       |    [Volume: app]|   |   |
|   |   |                                       v                 |   |   |
|   |   |                                 [ database ]            |   |   |
|   |   |                                  MySQL 9.7.4            |   |   |
|   |   |                                       |                 |   |   |
|   |   |                                  [Volume: my]           |   |   |
|   |   +---------------------------------------------------------+   |   |
|   +-----------------------------------------------------------------+   |
+-------------------------------------------------------------------------+
