# 🐳 Projeto 02 — Docker com Vagrant e Ansible

![Vagrant](https://img.shields.io/badge/Vagrant-1868F2?style=for-the-badge&logo=vagrant&logoColor=white)
![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)
![WordPress](https://img.shields.io/badge/WordPress-21759B?style=for-the-badge&logo=wordpress&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)

Provisionamento **100% via código** de um servidor Linux que sobe uma aplicação **WordPress** atrás de um **proxy reverso Nginx (camada 4)**, usando **Vagrant**, **Ansible** e **Docker**.

Com um único comando (`vagrant up`), a VM é criada, configurada e a aplicação fica disponível em:

> **http://192.168.56.122:8080**

---

## 📋 Sumário

- [Integrantes](#-integrantes)
- [Como funciona](#-como-funciona)
- [Arquitetura](#-arquitetura)
- [Estrutura do repositório](#-estrutura-do-repositório)
- [Pré-requisitos](#-pré-requisitos)
- [Como executar](#-como-executar)
- [Como verificar](#-como-verificar)
- [Detalhes de cada arquivo](#-detalhes-de-cada-arquivo)
- [Requisitos atendidos](#-requisitos-atendidos)
- [Comandos úteis](#-comandos-úteis)
- [Solução de problemas](#-solução-de-problemas)

---

## 👥 Integrantes

| Nome | Matrícula |
| :--- | :--- |
| **Samuel Menezes** | `20251380002` |
| **Vinícius Ribeiro Maia** | `20251380032` |

**Disciplina:** Administração de Sistemas Abertos
**Curso:** Superior de Tecnologia em Redes de Computadores — **IFPB Campus João Pessoa**
**Professor:** Leonidas Lima — **Período:** 2026.2

---

## ⚙️ Como funciona

O projeto segue um fluxo em **três etapas encadeadas**, cada ferramenta chamando a próxima:

```mermaid
flowchart LR
    A["🟦 <b>Vagrant</b><br/>Vagrantfile<br/><i>cria a VM</i>"] -->|chama| B["🟥 <b>Ansible</b><br/>playbook_ansible.yml<br/><i>configura a VM</i>"]
    B -->|chama| C["🐳 <b>Docker Compose</b><br/>docker-compose.yml<br/><i>sobe os containers</i>"]
    C --> D["🌐 <b>WordPress</b><br/>192.168.56.122:8080"]
```

| Etapa | Ferramenta | O que faz |
| :---: | :--- | :--- |
| **1** | **Vagrant** | Cria a VM Debian no VirtualBox (IP, hostname, memória) e chama o Ansible |
| **2** | **Ansible** | Atualiza o sistema, instala Docker + Compose v5, grava o `docker-compose.yml` na VM e executa `docker compose up -d` |
| **3** | **Docker Compose** | Cria a rede, os volumes e os 3 containers (proxy, WordPress e banco) |

---

## 🏗️ Arquitetura

```mermaid
flowchart TB
    U(["👤 Navegador<br/>http://192.168.56.122:8080"])

    subgraph HOST["💻 Máquina host — VirtualBox"]
        subgraph VM["🖥️ VM samuel.vinicius — Debian 12 Bookworm — 192.168.56.122"]
            subgraph NET["🔗 Rede Docker: wordpress (bridge)"]
                P["<b>webproxy</b><br/>Nginx — stream (camada 4)<br/>porta 8080"]
                W["<b>webserver</b><br/>WordPress (Apache + PHP)<br/>porta 80"]
                D["<b>database</b><br/>MySQL 9.7.4<br/>porta 3306"]
            end
            VA[("💾 volume <b>app</b><br/>/var/www/html")]
            VM2[("💾 volume <b>my</b><br/>/var/lib/mysql")]
        end
    end

    U -->|"TCP 8080 (única porta exposta)"| P
    P -->|"TCP 80"| W
    W -->|"TCP 3306"| D
    W --- VA
    D --- VM2
```

**Pontos principais:**

- 🔒 **Só o `webproxy` é exposto** para fora da rede Docker (porta `8080`). O WordPress e o MySQL só são acessíveis **dentro** da rede `wordpress`.
- 🔀 O Nginx trabalha em **camada 4 (TCP)** com o módulo `stream`: ele não interpreta HTTP, apenas encaminha a conexão TCP da porta `8080` para `webserver:80`.
- 🧭 Os containers se encontram **pelo nome** (`webserver`, `database`) graças ao DNS interno da rede Docker.
- 💾 Os dados ficam em **volumes persistentes** (`app` e `my`): mesmo removendo os containers, o site e o banco continuam salvos.

---

## 📁 Estrutura do repositório

```text
projeto-docker-vagrant-ansible/
├── Vagrantfile            # 1️⃣ Cria a VM e chama o Ansible
├── playbook_ansible.yml   # 2️⃣ Configura a VM e sobe a aplicação
├── Dockerfile             # 🐳 Imagem personalizada do Nginx (webproxy)
├── docker-compose.yml     # 3️⃣ Containers, rede e volumes
├── verifica-proj2.sh      # ✅ Script de verificação fornecido pelo professor
└── README.md
```

> Os **quatro entregáveis** do projeto são: `Vagrantfile`, `playbook_ansible.yml`, `Dockerfile` e `docker-compose.yml`.

---

## 🧰 Pré-requisitos

Na máquina host (onde o `vagrant up` será executado):

| Software | Para quê |
| :--- | :--- |
| [VirtualBox](https://www.virtualbox.org/) | Provider que executa a VM |
| [Vagrant](https://developer.hashicorp.com/vagrant/install) | Cria e gerencia a VM |
| [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) | Provisiona a VM (o Vagrant chama o Ansible do host) |
| Acesso à internet | Baixar a box Debian, pacotes do Docker e imagens do Docker Hub |

---

## 🚀 Como executar

```bash
# 1. Clonar o repositório
git clone https://github.com/samu3l-mnzs/projeto-docker-vagrant-ansible.git
cd projeto-docker-vagrant-ansible

# 2. Subir tudo (VM + configuração + containers)
vagrant up
```

Ao final do provisionamento, abra no navegador:

> 🌐 **http://192.168.56.122:8080**

A tela de **instalação do WordPress** (seleção de idioma) deve aparecer. ✅

---

## ✅ Como verificar

### Script do professor

```bash
./verifica-proj2.sh
```

Ele mostra a versão do **Docker** e do **Docker Compose** instalados na VM e abre o Firefox em `http://192.168.56.122:8080`.

Saída esperada (resumida):

```text
192.168.56.122
 Version:           29.10.2
Docker Compose version v5.8.1
```

### Verificação manual

```bash
vagrant ssh -c "docker ps; docker volume ls; docker network ls"
```

Deve mostrar:

- **3 containers** rodando: `webproxy`, `webserver`, `database`
- **2 volumes**: `app` e `my`
- **1 rede**: `wordpress`
- Apenas o `webproxy` com porta publicada: `0.0.0.0:8080->8080/tcp`

---

## 🔍 Detalhes de cada arquivo

### 1️⃣ `Vagrantfile` — criação da VM

| Configuração | Valor |
| :--- | :--- |
| Provider | VirtualBox |
| Box | `debian/bookworm64` |
| Geração de chaves SSH | Desativada (`config.ssh.insert_key = false`) |
| IP (rede privada) | `192.168.56.122` → `1` + último dígito de cada matrícula (**2** e **2**) |
| Hostname | `samuel.vinicius` |
| Memória RAM | `1024` MB |
| Verificação de Guest Additions | Desabilitada (`vb.check_guest_additions = false`) |
| Provisionamento | Ansible → `playbook_ansible.yml` |

### 2️⃣ `playbook_ansible.yml` — configuração da VM

Tarefas executadas, em ordem:

1. **Atualiza** o cache de pacotes do sistema (APT)
2. Instala os pré-requisitos (`ca-certificates`, `curl`, `gnupg`)
3. Adiciona a **chave GPG** e o **repositório oficial do Docker** para Debian Bookworm
4. Instala **Docker Engine** e o **plugin Docker Compose v5**
5. Garante que o serviço `docker` está **iniciado e habilitado** no boot
6. Adiciona o usuário `vagrant` ao grupo `docker`
7. Cria o arquivo `.env` com as variáveis do banco (permissão `0600`)
8. Grava o conteúdo do `docker-compose.yml` em `/home/vagrant/`
9. Executa `docker compose up -d` para subir a aplicação

### 🐳 `Dockerfile` — imagem personalizada do Nginx

Imagem publicada no Docker Hub: **[`samuelmenezes/webproxy`](https://hub.docker.com/r/samuelmenezes/webproxy)**

| Requisito | Como foi feito |
| :--- | :--- |
| Base na imagem oficial | `FROM nginx:latest` |
| Load balance de **camada 4** | Bloco `stream` no `nginx.conf`: escuta na `8080` e encaminha para `webserver:80` |
| Ferramentas pré-instaladas | `iputils-ping` (ping) e `curl` |

Trecho principal da configuração:

```nginx
stream {
    upstream wordpress_backend {
        server webserver:80;
    }

    server {
        listen 8080;
        proxy_pass wordpress_backend;
    }
}
```

Para gerar e publicar a imagem novamente:

```bash
docker build -t samuelmenezes/webproxy:latest .
docker push samuelmenezes/webproxy:latest
```

### 3️⃣ `docker-compose.yml` — infraestrutura de containers

| Container | Imagem | Rede | Volume | Porta exposta |
| :--- | :--- | :--- | :--- | :--- |
| `webproxy` | `samuelmenezes/webproxy:latest` (personalizada) | `wordpress` | — | **8080** ✅ |
| `webserver` | `wordpress` (oficial) | `wordpress` | `app` → `/var/www/html` | — |
| `database` | `mysql:9.7.4` (oficial) | `wordpress` | `my` → `/var/lib/mysql` | — |

Detalhes:

- A rede e os volumes usam `name:` fixo, então aparecem exatamente como **`wordpress`**, **`app`** e **`my`** (sem o prefixo do projeto que o Compose adicionaria).
- As credenciais do banco vêm do arquivo `.env` criado pelo Ansible.
- `depends_on` define a ordem de inicialização: `database` → `webserver` → `webproxy`.
- `restart: unless-stopped` religa os containers automaticamente se a VM reiniciar.
- O MySQL usa `--innodb-buffer-pool-size=64M` e `--performance-schema=OFF` para caber nos **1024 MB** de RAM da VM.

---

## 📌 Requisitos atendidos

| Requisito da especificação | Status |
| :--- | :---: |
| VM criada com Vagrant (VirtualBox, `debian/bookworm64`) | ✅ |
| Geração de chaves SSH desativada | ✅ |
| IP `192.168.56.1XY` → `192.168.56.122` | ✅ |
| Hostname `nome1.nome2` → `samuel.vinicius` | ✅ |
| 1024 MB de RAM e verificação de Guest Additions desabilitada | ✅ |
| Ansible instala Docker e Docker Compose v5 | ✅ |
| Ansible insere o `docker-compose.yml` e executa o Compose | ✅ |
| Imagem personalizada do Nginx pública no Docker Hub | ✅ |
| Nginx com load balance de camada 4 (`8080` → `webserver:80`) | ✅ |
| `ping` e `curl` pré-instalados na imagem | ✅ |
| 3 containers: `webproxy`, `webserver`, `database` | ✅ |
| Volumes persistentes `app` (webserver) e `my` (database) | ✅ |
| Todos os containers na rede `wordpress` | ✅ |
| Apenas o `webproxy` exposto, na porta `8080` | ✅ |

---

## 🛠️ Comandos úteis

| Comando | O que faz |
| :--- | :--- |
| `vagrant up` | Cria e provisiona a VM |
| `vagrant provision` | Roda o Ansible de novo em uma VM já criada |
| `vagrant ssh` | Acessa a VM |
| `vagrant halt` | Desliga a VM |
| `vagrant destroy -f` | Apaga a VM (para testar do zero) |
| `vagrant ssh -c "docker ps"` | Lista os containers em execução |
| `vagrant ssh -c "docker logs webproxy"` | Mostra os logs do proxy |
| `vagrant ssh -c "docker exec webproxy curl -sI webserver"` | Testa a conexão do proxy com o WordPress |

---

## 🩺 Solução de problemas

<details>
<summary><b><code>verifica-proj2.sh</code> não mostra as versões / <code>Host key verification failed</code></b></summary>

Na primeira conexão (ou depois de recriar a VM), o SSH não conhece a chave da VM e recusa a conexão feita pelo Ansible. Para resolver:

```bash
ssh-keygen -R 192.168.56.122
ANSIBLE_HOST_KEY_CHECKING=False ./verifica-proj2.sh
```

Depois disso, o script volta a funcionar normalmente.
</details>

<details>
<summary><b>A página não abre logo após o <code>vagrant up</code></b></summary>

O MySQL pode levar alguns segundos para inicializar na primeira execução. Aguarde um pouco e confira:

```bash
vagrant ssh -c "docker ps"
vagrant ssh -c "docker logs database --tail 20"
```
</details>

<details>
<summary><b>Quero recomeçar do zero</b></summary>

```bash
vagrant destroy -f
vagrant up
```
</details>
