# Ansible Linux Server Automation

![Ansible](https://img.shields.io/badge/Ansible-Automation-EE0000?logo=ansible&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Containers-2496ED?logo=docker&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)

**Repository:**
https://github.com/JaveedMangaloregd/ansible-linux-server-automation

A practical configuration-management project using Ansible, YAML, Docker
Compose, Ubuntu 24.04, SSH, Jinja2, Nginx, Git and GitHub. Two Ubuntu
containers simulate Linux managed nodes so automation can be developed
and tested locally.

------------------------------------------------------------------------

## Contents

-   [1. Project overview](#1-project-overview)
-   [2. Architecture](#2-architecture)
-   [3. Technology stack](#3-technology-stack)
-   [4. Prerequisites](#4-prerequisites)
-   [5. Final directory tree](#5-final-directory-tree)
-   [6. Lab setup](#6-lab-setup)
-   [7. Phase 1 --- Managed nodes](#7-phase-1--managed-nodes)
-   [8. Phase 2 --- SSH access](#8-phase-2--ssh-access)
-   [9. Phase 3 --- Inventory](#9-phase-3--inventory)
-   [10. Phase 4 --- Ansible
    configuration](#10-phase-4--ansible-configuration)
-   [11. Phase 5 --- Connectivity test](#11-phase-5--connectivity-test)
-   [12. Phase 6 --- Server setup](#12-phase-6--server-setup)
-   [13. Phase 7 --- Users and groups](#13-phase-7--users-and-groups)
-   [14. Phase 8 --- Files and
    directories](#14-phase-8--files-and-directories)
-   [15. Phase 9 --- Services, monitoring and
    cron](#15-phase-9--services-monitoring-and-cron)
-   [16. Phase 10 --- Run initial
    playbooks](#16-phase-10--run-initial-playbooks)
-   [17. Phase 11 --- Variables](#17-phase-11--variables)
-   [18. Phase 12 --- Jinja2 templates](#18-phase-12--jinja2-templates)
-   [19. Phase 13 --- Handlers](#19-phase-13--handlers)
-   [20. Phase 14 --- Tags](#20-phase-14--tags)
-   [21. Phase 15 --- Roles](#21-phase-15--roles)
-   [22. Phase 16 --- Docker port
    publishing](#22-phase-16--docker-port-publishing)
-   [23. Phase 17 --- Validation and
    idempotency](#23-phase-17--validation-and-idempotency)
-   [24. Phase 18 --- Git and GitHub](#24-phase-18--git-and-github)
-   [25. Troubleshooting reference](#25-troubleshooting-reference)
-   [26. Useful commands](#26-useful-commands)
-   [27. Learning outcomes and future
    improvements](#27-learning-outcomes-and-future-improvements)

------------------------------------------------------------------------

## 1. Project overview

### Objective

Automate the configuration of two Linux servers using Ansible. The
project demonstrates:

-   SSH-based Ansible connectivity.
-   Package installation and server preparation.
-   Linux user and group management.
-   File and directory management.
-   Nginx installation and configuration.
-   Basic CPU, memory and disk information gathering.
-   Cron job configuration.
-   Variables and inventory group variables.
-   Jinja2 templates.
-   Handlers and tags.
-   Reusable Ansible roles.
-   Playbook validation and idempotency.
-   Git version control and GitHub publishing.

### Managed nodes

  ----------------------------------------------------------------------------
  Inventory    Docker             Host SSH port   Container port Role
  host         container                                         
  ------------ --------------- ---------------- ---------------- -------------
  `web`        `ansible-web`               2221               22 Nginx web
                                                                 server

  `app`        `ansible-app`               2222               22 Application
                                                                 server
  ----------------------------------------------------------------------------

The web node also publishes host port `8081` to container port `8080`
for the HTTP test.

## 2. Architecture

``` text
Developer workstation (Ubuntu / WSL)
                 |
               Ansible
                 |
          SSH key authentication
             /          \
            /            \
     127.0.0.1:2221   127.0.0.1:2222
           |                 |
      Docker container  Docker container
       ansible-web        ansible-app
       Ubuntu 24.04       Ubuntu 24.04
           |
         Nginx :8080
           |
    Docker port mapping
     localhost:8081
           |
      HTTP response
```

Ansible runs on the controller and connects to the containers over SSH.
The managed nodes receive configuration through Ansible modules and
playbooks.

## 3. Technology stack

  Tool             Use
  ---------------- -------------------------------------------------------
  Ansible          Configuration management
  YAML             Playbooks, inventory variables and role configuration
  Docker           Local managed-node environment
  Docker Compose   Container lifecycle and port mapping
  Ubuntu 24.04     Managed-node OS
  OpenSSH          Remote access
  Nginx            Web server
  Jinja2           Dynamic configuration templates
  Git / GitHub     Version control and project hosting
  WSL2             Linux development environment on Windows

## 4. Prerequisites

Required tools: Ubuntu/WSL2, Docker Desktop with WSL integration or
Docker Engine, Docker Compose, Python 3, Ansible, Git and an SSH key
pair.

Check versions:

``` bash
ansible --version
python3 --version
docker --version
docker compose version
git --version
```

Install controller utilities if needed:

``` bash
sudo apt update
sudo apt install -y ansible git openssh-client tree curl
```

## 5. Final directory tree

The intended final project structure is:

``` text
ansible-linux-automation/
├── ansible.cfg
├── docker-compose.yml
├── .gitignore
├── README.md
├── inventory/
│   ├── hosts.ini
│   └── group_vars/
│       └── all.yml
├── managed-node/
│   ├── Dockerfile
│   └── authorized_keys
├── playbooks/
│   ├── site.yml
│   ├── server_setup.yml
│   ├── user_management.yml
│   ├── file_management.yml
│   ├── service_management.yml
│   ├── monitoring.yml
│   ├── cron_setup.yml
│   ├── variables_demo.yml
│   ├── template_demo.yml
│   ├── handlers_demo.yml
│   └── tags_demo.yml
├── roles/
│   ├── common/
│   │   ├── defaults/main.yml
│   │   └── tasks/main.yml
│   ├── users/
│   │   ├── defaults/main.yml
│   │   └── tasks/main.yml
│   └── nginx/
│       ├── defaults/main.yml
│       ├── handlers/main.yml
│       ├── tasks/main.yml
│       └── templates/default.conf.j2
└── templates/
    ├── app.conf.j2
    └── nginx.conf.j2
```

Keep one authoritative shared variable file at
`inventory/group_vars/all.yml`. Do not maintain conflicting duplicate
copies in the project root and `playbooks/group_vars`.

## 6. Lab setup

Create directories:

``` bash
mkdir -p ~/ansible-linux-automation
cd ~/ansible-linux-automation

mkdir -p inventory/group_vars managed-node playbooks templates
mkdir -p roles/common/{tasks,defaults}
mkdir -p roles/users/{tasks,defaults}
mkdir -p roles/nginx/{tasks,handlers,defaults,templates}
```

### Docker Compose --- `docker-compose.yml`

``` yaml
services:
  web-server:
    build: ./managed-node
    container_name: ansible-web
    ports:
      - "2221:22"
      - "8081:8080"

  app-server:
    build: ./managed-node
    container_name: ansible-app
    ports:
      - "2222:22"
```

### Managed-node image --- `managed-node/Dockerfile`

``` dockerfile
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y openssh-server python3 sudo && \
    mkdir -p /var/run/sshd /home/ansible/.ssh && \
    useradd -m -s /bin/bash ansible && \
    echo 'ansible ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ansible && \
    chmod 0440 /etc/sudoers.d/ansible && \
    chown -R ansible:ansible /home/ansible/.ssh && \
    chmod 700 /home/ansible/.ssh

COPY authorized_keys /home/ansible/.ssh/authorized_keys

RUN chown ansible:ansible /home/ansible/.ssh/authorized_keys && \
    chmod 600 /home/ansible/.ssh/authorized_keys

EXPOSE 22 8080

CMD ["/usr/sbin/sshd", "-D"]
```

`authorized_keys` must contain the public key matching the controller's
private key. Never put the private key in the image or repository.

Build and start:

``` bash
docker compose up -d --build
docker ps
```

## 7. Phase 1 --- Managed nodes

The two Ubuntu containers simulate independent Linux servers.

``` bash
docker compose up -d --build
docker ps
docker logs ansible-web
docker logs ansible-app
```

Inspect a node:

``` bash
docker exec -it ansible-web bash
cat /etc/os-release
id ansible
python3 --version
exit
```

**Troubleshooting**

  -----------------------------------------------------------------------
  Symptom                             Check
  ----------------------------------- -----------------------------------
  Container exits                     `docker logs ansible-web`

  Port already allocated              Find the process/container using
                                      that host port; change the
                                      host-side port if needed

  Docker daemon unavailable           Start Docker Desktop or Docker
                                      Engine

  Build error                         Inspect Dockerfile and rebuild with
                                      `docker compose build --no-cache`
  -----------------------------------------------------------------------

## 8. Phase 2 --- SSH access

Create a dedicated key pair for this lab if you do not already have one:

``` bash
ssh-keygen -t ed25519 -C "ansible-lab"
```

Choose a path such as `~/.ssh/ansible_lab`. Copy the public key into the
build context:

``` bash
cp ~/.ssh/ansible_lab.pub managed-node/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/ansible_lab
chmod 644 ~/.ssh/ansible_lab.pub
docker compose up -d --build
```

Test SSH:

``` bash
ssh -i ~/.ssh/ansible_lab -p 2221 ansible@127.0.0.1
ssh -i ~/.ssh/ansible_lab -p 2222 ansible@127.0.0.1
```

Exit each remote shell with `exit`.

**Troubleshooting**

-   `Permission denied (publickey)`: ensure the public key in
    `authorized_keys` matches the private key being used.
-   `Connection refused`: check `docker ps` and the published SSH ports.
-   `UNPROTECTED PRIVATE KEY FILE`: run `chmod 600 ~/.ssh/ansible_lab`.
-   Host key changed after container rebuild: remove only the matching
    disposable lab host entry, e.g. `ssh-keygen -R '[127.0.0.1]:2221'`,
    then reconnect.

## 9. Phase 3 --- Inventory

Create `inventory/hosts.ini`:

``` ini
[webservers]
web ansible_host=127.0.0.1 ansible_port=2221

[appservers]
app ansible_host=127.0.0.1 ansible_port=2222

[all:vars]
ansible_user=ansible
ansible_ssh_private_key_file=/home/YOUR_LINUX_USER/.ssh/ansible_lab
ansible_python_interpreter=/usr/bin/python3
```

Replace `YOUR_LINUX_USER` and the key path with the actual controller
user and private-key path. Keep the private key outside the repository.

Inspect inventory:

``` bash
ansible-inventory --list
ansible-inventory --graph
```

Expected groups:

``` text
@all:
  |--@webservers:
  |  |--web
  |--@appservers:
  |  |--app
```

**Troubleshooting:** Check group names, INI syntax, SSH port values and
key path. Use `ansible-inventory --graph -vvv` for detail.

## 10. Phase 4 --- Ansible configuration

Create project-root `ansible.cfg`:

``` ini
[defaults]
inventory = ./inventory/hosts.ini
host_key_checking = False
remote_user = ansible
timeout = 30
roles_path = ./roles

[privilege_escalation]
become = True
become_method = sudo
become_user = root
```

Check active configuration:

``` bash
ansible --version
ansible-config dump --only-changed
```

`host_key_checking = False` is used here for the disposable local lab
only. For production, manage and verify SSH host keys.

**Troubleshooting:** Run Ansible from the project root and confirm the
configuration filename is exactly `ansible.cfg`.

## 11. Phase 5 --- Connectivity test

``` bash
ansible all -m ping
ansible all -m command -a "whoami"
ansible all -m command -a "hostname"
```

Expected ping result includes `"ping": "pong"` for both `web` and `app`.

**Troubleshooting**

-   `UNREACHABLE`: check container status, SSH ports and connectivity.
-   `Permission denied`: compare public and private keys.
-   Python interpreter error: ensure `python3` is installed in the
    managed-node image.
-   Sudo error: inspect `/etc/sudoers.d/ansible` inside the container.

## 12. Phase 6 --- Server setup

Create `playbooks/server_setup.yml`:

``` yaml
---
- name: Prepare Linux servers
  hosts: all
  become: yes
  tasks:
    - name: Update APT cache
      ansible.builtin.apt:
        update_cache: yes
        cache_valid_time: 3600

    - name: Install common packages
      ansible.builtin.apt:
        name:
          - curl
          - git
          - vim
          - htop
          - unzip
          - wget
          - tree
        state: present

    - name: Create devops user
      ansible.builtin.user:
        name: devops
        shell: /bin/bash
        create_home: yes
        state: present

    - name: Create project directory
      ansible.builtin.file:
        path: /opt/devops-project
        state: directory
        owner: devops
        group: devops
        mode: '0755'
```

Run and verify:

``` bash
ansible-playbook playbooks/server_setup.yml
ansible all -m command -a "id devops"
ansible all -m command -a "ls -ld /opt/devops-project"
```

**Troubleshooting:** For APT lock errors, wait for package operations to
finish. For permission errors, confirm `become: yes` and sudo access.
Installing `tree` on managed nodes does not install it on the
controller.

## 13. Phase 7 --- Users and groups

Create `playbooks/user_management.yml`:

``` yaml
---
- name: Manage Linux users and groups
  hosts: all
  become: yes
  tasks:
    - name: Create developers group
      ansible.builtin.group:
        name: developers
        state: present

    - name: Create testers group
      ansible.builtin.group:
        name: testers
        state: present

    - name: Create developer user
      ansible.builtin.user:
        name: developer1
        groups: developers
        append: yes
        shell: /bin/bash
        create_home: yes
        state: present

    - name: Create tester user
      ansible.builtin.user:
        name: tester1
        groups: testers
        append: yes
        shell: /bin/bash
        create_home: yes
        state: present

    - name: Create shared development directory
      ansible.builtin.file:
        path: /opt/development
        state: directory
        owner: root
        group: developers
        mode: '2775'
```

Run and verify:

``` bash
ansible-playbook playbooks/user_management.yml
ansible all -m command -a "id developer1"
ansible all -m command -a "id tester1"
ansible all -m command -a "ls -ld /opt/development"
```

Mode `2775` sets the setgid bit on the directory, helping new entries
inherit its group.

**Troubleshooting:** Create groups before users. Use `append: yes` to
preserve other supplementary group memberships. Check `id username` and
directory ownership/mode.

## 14. Phase 8 --- Files and directories

Create `playbooks/file_management.yml`:

``` yaml
---
- name: Manage application files
  hosts: all
  become: yes
  tasks:
    - name: Create application directory
      ansible.builtin.file:
        path: /opt/application
        state: directory
        owner: devops
        group: devops
        mode: '0755'

    - name: Create application configuration
      ansible.builtin.copy:
        dest: /opt/application/app.conf
        content: |
          APP_NAME=SampleApplication
          ENVIRONMENT=Development
          PORT=8080
        owner: devops
        group: devops
        mode: '0644'

    - name: Create deployment log
      ansible.builtin.file:
        path: /opt/application/deployment.log
        state: touch
        owner: devops
        group: devops
        mode: '0644'
```

Run and verify:

``` bash
ansible-playbook playbooks/file_management.yml
ansible all -m command -a "ls -la /opt/application"
ansible all -m command -a "cat /opt/application/app.conf"
```

**Troubleshooting:** Ensure the parent directory exists first; check
`owner`, `group`, and quoted file modes; verify YAML indentation.

## 15. Phase 9 --- Services, monitoring and cron

### Nginx --- `playbooks/service_management.yml`

``` yaml
---
- name: Install and manage Nginx
  hosts: webservers
  become: yes
  tasks:
    - name: Install Nginx
      ansible.builtin.apt:
        name: nginx
        state: present
        update_cache: yes

    - name: Check whether Nginx is running
      ansible.builtin.command: pgrep nginx
      register: nginx_status
      changed_when: false
      failed_when: false

    - name: Start Nginx if not running
      ansible.builtin.command: nginx
      when: nginx_status.rc != 0
```

Run:

``` bash
ansible-playbook playbooks/service_management.yml
```

### Monitoring --- `playbooks/monitoring.yml`

``` yaml
---
- name: Collect basic Linux server information
  hosts: all
  become: yes
  tasks:
    - name: Get CPU count
      ansible.builtin.command: nproc
      register: cpu_count
      changed_when: false

    - name: Get memory information
      ansible.builtin.command: free -h
      register: memory_info
      changed_when: false

    - name: Get root filesystem usage
      ansible.builtin.command: df -h /
      register: disk_info
      changed_when: false

    - name: Display server report
      ansible.builtin.debug:
        msg:
          - "Host: {{ inventory_hostname }}"
          - "CPU count: {{ cpu_count.stdout }}"
          - "Memory: {{ memory_info.stdout }}"
          - "Disk: {{ disk_info.stdout }}"
```

Run:

``` bash
ansible-playbook playbooks/monitoring.yml
```

### Cron --- `playbooks/cron_setup.yml`

``` yaml
---
- name: Configure scheduled tasks
  hosts: all
  become: yes
  tasks:
    - name: Install cron package
      ansible.builtin.apt:
        name: cron
        state: present
        update_cache: yes

    - name: Create daily disk health check
      ansible.builtin.cron:
        name: Daily Linux health check
        minute: "0"
        hour: "9"
        job: "df -h / >> /var/log/disk-health.log 2>&1"
        user: root
```

Run and inspect:

``` bash
ansible-playbook playbooks/cron_setup.yml
ansible all -m command -a "crontab -l"
```

**Important:** The cron package and crontab entry do not prove that the
cron daemon is running. These minimal containers use SSH as their main
process; configure and verify the daemon separately if actual scheduled
execution is required.

**Troubleshooting**

-   `crontab: command not found`: install `cron` before using the cron
    module.
-   `systemctl` unavailable: expected in a minimal container; use
    process-based checks or practise systemd on a VM.
-   Nginx bind error: inspect `pgrep nginx` and `ss -tlnp`; do not start
    a second master process on an occupied port.

## 16. Phase 10 --- Run initial playbooks

Run each learning playbook:

``` bash
ansible-playbook playbooks/server_setup.yml
ansible-playbook playbooks/user_management.yml
ansible-playbook playbooks/file_management.yml
ansible-playbook playbooks/service_management.yml
ansible-playbook playbooks/monitoring.yml
ansible-playbook playbooks/cron_setup.yml
ansible all -m ping
```

These individual playbooks demonstrate separate tasks. The consolidated
`site.yml` later applies reusable roles.

## 17. Phase 11 --- Variables

Create `inventory/group_vars/all.yml`:

``` yaml
---
admin_user: devops

common_packages:
  - curl
  - git
  - vim
  - htop
  - unzip
  - wget
  - tree

app_directory: /opt/devops-project
app_name: DevOpsAutomation
app_environment: Development
app_port: 8080
```

Create `playbooks/variables_demo.yml`:

``` yaml
---
- name: Configure servers using variables
  hosts: all
  become: yes
  tasks:
    - name: Create admin user
      ansible.builtin.user:
        name: "{{ admin_user }}"
        shell: /bin/bash
        create_home: yes
        state: present

    - name: Install common packages
      ansible.builtin.apt:
        name: "{{ common_packages }}"
        state: present

    - name: Create application directory
      ansible.builtin.file:
        path: "{{ app_directory }}"
        state: directory
        owner: "{{ admin_user }}"
        group: "{{ admin_user }}"
        mode: '0755'
```

Run and verify:

``` bash
ansible all -m debug -a "var=admin_user"
ansible all -m debug -a "var=common_packages"
ansible-playbook playbooks/variables_demo.yml
ansible all -m command -a "id devops"
```

**Troubleshooting --- `admin_user is undefined`:**

1.  Confirm the file is `inventory/group_vars/all.yml`.
2.  Confirm `ansible.cfg` points to `./inventory/hosts.ini`.
3.  Run commands from the project root.
4.  Check YAML indentation and variable spelling.
5.  Avoid duplicate conflicting `group_vars/all.yml` files.

## 18. Phase 12 --- Jinja2 templates

Create `templates/app.conf.j2`:

``` jinja2
APP_NAME={{ app_name }}
ENVIRONMENT={{ app_environment }}
PORT={{ app_port }}
HOST={{ inventory_hostname }}
SERVER_HOSTNAME={{ ansible_hostname }}
```

Create `playbooks/template_demo.yml`:

``` yaml
---
- name: Generate application configuration
  hosts: all
  become: yes
  tasks:
    - name: Create application directory
      ansible.builtin.file:
        path: "{{ app_directory }}"
        state: directory
        owner: "{{ admin_user }}"
        group: "{{ admin_user }}"
        mode: '0755'

    - name: Generate configuration from template
      ansible.builtin.template:
        src: ../templates/app.conf.j2
        dest: "{{ app_directory }}/app.conf"
        owner: "{{ admin_user }}"
        group: "{{ admin_user }}"
        mode: '0644'
```

Run and verify:

``` bash
ansible-playbook playbooks/template_demo.yml
ansible all -m command -a "cat /opt/devops-project/app.conf"
```

**Troubleshooting:** Check the template path, variables in
`inventory/group_vars/all.yml`, and Jinja2 delimiters `{{ ... }}`.

## 19. Phase 13 --- Handlers

Create `templates/nginx.conf.j2`:

``` nginx
server {
    listen 8080;
    server_name localhost;

    location / {
        default_type text/plain;
        return 200 "Hello from {{ inventory_hostname }} - Managed by Ansible\n";
    }
}
```

Create `playbooks/handlers_demo.yml`:

``` yaml
---
- name: Configure Nginx using handlers
  hosts: webservers
  become: yes
  tasks:
    - name: Install Nginx
      ansible.builtin.apt:
        name: nginx
        state: present

    - name: Deploy Nginx configuration
      ansible.builtin.template:
        src: ../templates/nginx.conf.j2
        dest: /etc/nginx/sites-available/default
        mode: '0644'
      notify: Reload Nginx

    - name: Check whether Nginx is running
      ansible.builtin.command: pgrep nginx
      register: nginx_status
      changed_when: false
      failed_when: false

    - name: Start Nginx if not running
      ansible.builtin.command: nginx
      when: nginx_status.rc != 0

  handlers:
    - name: Reload Nginx
      ansible.builtin.command: nginx -s reload
```

Run and verify:

``` bash
ansible-playbook playbooks/handlers_demo.yml
ansible web -m command -a "nginx -t"
ansible web -m command -a "ss -tlnp"
```

Handlers run when notified by a changed task, normally at the end of the
play.

**Important Nginx validation note:** A `server {}` site block is
included inside Nginx's `http` context. Do not validate it as a
standalone main configuration using `nginx -t -c <temporary-file>`; that
causes `"server" directive is not allowed here`. Validate the installed
full configuration using `nginx -t`.

**Troubleshooting:** If reload fails, verify Nginx is running first. If
bind fails, inspect listening processes with `ss -tlnp` and avoid
starting another master process.

## 20. Phase 14 --- Tags

Create `playbooks/tags_demo.yml`:

``` yaml
---
- name: Demonstrate Ansible tags
  hosts: all
  become: yes
  tasks:
    - name: Install monitoring tools
      ansible.builtin.apt:
        name:
          - htop
          - tree
        state: present
      tags:
        - packages

    - name: Create DevOps directory
      ansible.builtin.file:
        path: /opt/devops-tools
        state: directory
        mode: '0755'
      tags:
        - directories

    - name: Get hostname
      ansible.builtin.command: hostname
      register: host_name
      changed_when: false
      tags:
        - monitoring

    - name: Display hostname
      ansible.builtin.debug:
        var: host_name.stdout
      tags:
        - monitoring
```

List and run tags:

``` bash
ansible-playbook playbooks/tags_demo.yml --list-tags
ansible-playbook playbooks/tags_demo.yml --list-tasks
ansible-playbook playbooks/tags_demo.yml --tags packages
ansible-playbook playbooks/tags_demo.yml --tags directories
ansible-playbook playbooks/tags_demo.yml --tags monitoring
```

**Troubleshooting:** Check tag spelling and use `--list-tasks` /
`--list-tags` to confirm which tasks will run.

## 21. Phase 15 --- Roles

Roles package related tasks, defaults, handlers and templates into
reusable units.

### Common role --- `roles/common/defaults/main.yml`

``` yaml
---
common_packages:
  - curl
  - git
  - vim
  - htop
  - unzip
  - wget
```

### Common role --- `roles/common/tasks/main.yml`

``` yaml
---
- name: Update APT cache
  ansible.builtin.apt:
    update_cache: yes
    cache_valid_time: 3600

- name: Install common packages
  ansible.builtin.apt:
    name: "{{ common_packages }}"
    state: present
```

### Users role --- `roles/users/defaults/main.yml`

``` yaml
---
managed_users:
  - devops
  - developer1
  - tester1
```

### Users role --- `roles/users/tasks/main.yml`

``` yaml
---
- name: Create managed Linux users
  ansible.builtin.user:
    name: "{{ item }}"
    shell: /bin/bash
    create_home: yes
    state: present
  loop: "{{ managed_users }}"
```

### Nginx role --- `roles/nginx/defaults/main.yml`

``` yaml
---
nginx_port: 8080
nginx_message: "Ansible managed Nginx server"
```

### Nginx role --- `roles/nginx/templates/default.conf.j2`

``` nginx
server {
    listen {{ nginx_port }};
    server_name localhost;

    location / {
        default_type text/plain;
        return 200 "{{ nginx_message }} - {{ inventory_hostname }}\n";
    }
}
```

### Nginx role --- `roles/nginx/tasks/main.yml`

``` yaml
---
- name: Install Nginx
  ansible.builtin.apt:
    name: nginx
    state: present

- name: Deploy Nginx configuration
  ansible.builtin.template:
    src: default.conf.j2
    dest: /etc/nginx/sites-available/default
    owner: root
    group: root
    mode: '0644'
  notify: Reload Nginx

- name: Check whether Nginx is running
  ansible.builtin.command: pgrep nginx
  register: nginx_status
  changed_when: false
  failed_when: false

- name: Start Nginx if not running
  ansible.builtin.command: nginx
  when: nginx_status.rc != 0
```

### Nginx role --- `roles/nginx/handlers/main.yml`

``` yaml
---
- name: Reload Nginx
  ansible.builtin.command: nginx -s reload
```

### Main playbook --- `playbooks/site.yml`

``` yaml
---
- name: Configure all Linux servers
  hosts: all
  become: yes
  roles:
    - common
    - users

- name: Configure web servers
  hosts: webservers
  become: yes
  roles:
    - nginx
```

Run and inspect:

``` bash
ansible-playbook playbooks/site.yml --syntax-check
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml --list-hosts
ansible-playbook playbooks/site.yml --list-tasks
```

**Troubleshooting --- role not found**

-   Confirm roles are in the project-root `roles/` folder.
-   Confirm `ansible.cfg` includes `roles_path = ./roles`.
-   Confirm `roles/common/tasks/main.yml` exists.
-   Run from the project root.
-   Inspect with `find roles -maxdepth 4 -type f`.

## 22. Phase 16 --- Docker port publishing

The web service must publish host `8081` to container `8080`:

``` yaml
services:
  web-server:
    build: ./managed-node
    container_name: ansible-web
    ports:
      - "2221:22"
      - "8081:8080"
```

Apply changes:

``` bash
docker compose up -d --build
docker ps
```

Container recreation may reset runtime changes. Re-test connectivity and
reapply Ansible:

``` bash
ansible all -m ping
ansible-playbook playbooks/site.yml
```

Inspect Nginx:

``` bash
docker exec ansible-web nginx -t
docker exec ansible-web pgrep nginx
docker exec ansible-web ss -tlnp
```

Test from the controller:

``` bash
curl http://localhost:8081
```

Expected response from the role template:

``` text
Ansible managed Nginx server - web
```

**Troubleshooting --- curl cannot connect**

1.  `docker ps`: verify `0.0.0.0:8081->8080/tcp`.
2.  Check Compose contains `"8081:8080"` under `web-server`.
3.  Check Nginx listens on container port `8080`.
4.  Run `nginx -t`.
5.  Check `pgrep nginx` and `ss -tlnp`.
6.  Apply changed Compose configuration with
    `docker compose up -d --build`.
7.  Re-run the Ansible playbook after a container rebuild.

## 23. Phase 17 --- Validation and idempotency

Syntax:

``` bash
ansible-playbook playbooks/site.yml --syntax-check
```

Inventory and target review:

``` bash
ansible-inventory --graph
ansible-playbook playbooks/site.yml --list-hosts
ansible-playbook playbooks/site.yml --list-tasks
```

Connectivity:

``` bash
ansible all -m ping
```

Apply configuration twice:

``` bash
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml
```

The second run should ideally report `changed=0` on each host when the
managed state has not changed. Investigate any task that continues to
report changes. Raw command tasks often need `changed_when: false` or
more appropriate state-aware logic.

Verify:

``` bash
ansible all -m command -a "id devops"
ansible all -m command -a "id developer1"
ansible all -m command -a "id tester1"
ansible web -m command -a "nginx -t"
ansible web -m command -a "ss -tlnp"
curl http://localhost:8081
```

**Troubleshooting:** If the second run changes state, inspect the exact
changed task, template output and command task change reporting. Use
`-vvv` for detailed output.

## 24. Phase 18 --- Git and GitHub

### `.gitignore`

Create or review `.gitignore`:

``` gitignore
# Secrets and private keys
*.pem
*.key
id_rsa
id_ed25519
ansible_lab
github_key
.vault_pass
.env

# Ansible
*.retry
.vault

# Python
__pycache__/
*.pyc

# Logs
*.log
```

Never commit a private key, PAT, password or secret. A public
`authorized_keys` file is not a private key, but a dedicated project
public key is preferable to publishing a personal public key.

### Review files before staging

``` bash
git status
git ls-files
find . -type f \( -name "*.pem" -o -name "*.key" -o -name "id_rsa" -o -name "id_ed25519" \)

cat inventory/hosts.ini
cat ansible.cfg
cat docker-compose.yml
```

Review for credentials, personal paths and machine-specific details.
Filename scanning alone cannot detect secrets embedded in other files.

### Configure remote

``` bash
git init
git status
git remote -v
```

If `origin` already exists:

``` bash
git remote set-url origin https://github.com/JaveedMangaloregd/ansible-linux-server-automation.git
```

If there is no `origin`:

``` bash
git remote add origin https://github.com/JaveedMangaloregd/ansible-linux-server-automation.git
```

### Stage and inspect

``` bash
git add .
git status
git diff --cached --stat
git diff --cached
```

Inspect the staged diff before committing. Do not proceed if secrets or
private keys appear.

### Commit and push

``` bash
git commit -m "Initial commit: Ansible Linux server automation"
git branch -M main
git push -u origin main
```

For HTTPS Git authentication, use a GitHub Personal Access Token (PAT)
when Git prompts for a password; the normal GitHub account password is
not accepted for Git operations. A fine-grained token should be
restricted to this repository with **Contents: Read and write**. Never
paste a token into source code, the remote URL, screenshots or chat.
Revoke it if exposed.

Official references:

-   [Managing personal access
    tokens](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens)
-   [GitHub HTTPS
    authentication](https://docs.github.com/en/authentication/connecting-to-github-with-https/about-authentication-to-github)

### Verify publication

Open the repository:

https://github.com/JaveedMangaloregd/ansible-linux-server-automation

Check that README renders, expected files are present and no
secret/private key has been published.

**Git troubleshooting**

  --------------------------------------------------------------------------------------
  Error                                   Action
  --------------------------------------- ----------------------------------------------
  `remote origin already exists`          Use
                                          `git remote set-url origin <repository-url>`

  `src refspec main does not match any`   Create a commit first, then rename the branch

  `Authentication failed`                 Check PAT validity and repository Contents
                                          read/write permission

  `Repository not found`                  Check URL, account and repository access

  `rejected (fetch first)`                Inspect remote commits; do not force-push
                                          blindly

  Token exposed                           Revoke it immediately and create a replacement
  --------------------------------------------------------------------------------------

## 25. Troubleshooting reference

### Ansible cannot connect

``` bash
docker ps
ansible-inventory --graph
ansible all -m ping -vvv
```

Check container status, SSH ports, key path and public-key installation.

### Variable undefined

``` bash
ansible all -m debug -a "var=admin_user"
```

Check `inventory/group_vars/all.yml`, YAML syntax and inventory
configuration.

### Role not found

``` bash
pwd
find roles -maxdepth 4 -type f
ansible --version
```

Check `roles_path = ./roles` and project-root role folders.

### Nginx config fails

``` bash
ansible web -m command -a "nginx -t"
docker exec ansible-web nginx -t
```

A `server {}` site block must be included in the `http` context, not
treated as a complete main config.

### Port 8081 unavailable

``` bash
docker ps
docker exec ansible-web ss -tlnp
curl -v http://localhost:8081
```

Confirm Docker maps `8081:8080` and Nginx listens on container port
`8080`.

### Containers recreated

``` bash
docker compose up -d --build
ansible all -m ping
ansible-playbook playbooks/site.yml
```

Recreation can reset runtime state; reapply the desired configuration.

## 26. Useful commands

  ---------------------------------------------------------------------------------
  Command                                       Purpose
  --------------------------------------------- -----------------------------------
  `ansible --version`                           Ansible version and config path

  `ansible-inventory --graph`                   Inventory groups

  `ansible all -m ping`                         Connectivity test

  `ansible all -m command -a "hostname"`        Remote command

  `ansible-playbook file.yml --syntax-check`    Syntax validation

  `ansible-playbook file.yml --list-hosts`      Target hosts

  `ansible-playbook file.yml --list-tasks`      List tasks

  `ansible-playbook file.yml --list-tags`       List tags

  `ansible-playbook file.yml --tags packages`   Run selected tag

  `ansible-playbook file.yml -vvv`              Verbose troubleshooting

  `ansible-playbook file.yml --check`           Check mode / simulation for
                                                supported modules

  `ansible-playbook file.yml --diff`            Show supported file differences

  `docker ps`                                   Running containers and port
                                                mappings

  `docker logs ansible-web`                     Container logs

  `docker exec -it ansible-web bash`            Open container shell

  `curl http://localhost:8081`                  Test Nginx from controller
  ---------------------------------------------------------------------------------

Check mode is not a perfect simulation for every module or command.

## 27. Learning outcomes and future improvements

### Skills practised

-   Linux server administration fundamentals.
-   Docker and Docker Compose.
-   SSH key-based remote access.
-   Ansible inventories, configuration and playbooks.
-   YAML syntax and Jinja2 templates.
-   Package, user, group, file and directory management.
-   Nginx configuration and process checks.
-   Monitoring information gathering and cron configuration.
-   Handlers, tags, roles, variables and idempotency.
-   Git workflow and GitHub publishing.
-   Troubleshooting connectivity, variables, role paths, service ports
    and configuration validation.

### Future improvements

1.  Replace local Docker managed nodes with AWS EC2 instances.
2.  Separate development and production inventories.
3.  Encrypt secrets using Ansible Vault.
4.  Add GitHub Actions for syntax checks and `ansible-lint`.
5.  Add an application deployment role.
6.  Use Terraform to provision infrastructure and Ansible to configure
    it.
7.  Add monitoring and centralized logging.

These are future extensions; they are not required to run the current
local lab.

------------------------------------------------------------------------

**Author:** Javeed\
**GitHub:** https://github.com/JaveedMangaloregd\
**Project:**
https://github.com/JaveedMangaloregd/ansible-linux-server-automation
