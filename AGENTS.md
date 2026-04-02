# AGENTS.md - Kubernetes Admin Operations (Ansible)

## Project Overview
Ansible playbooks for Kubernetes cluster deployment using kubeadm. Supports single-node, high-availability (stacked/external etcd), and node addition/removal operations.

## Commands

### Core Ansible Commands
```bash
# Run a specific playbook
ansible-playbook -i hosts.ini tasks/<task-name>.yaml

# Run with tags (e.g., etcd only)
ansible-playbook -i hosts.ini --tags=etcd-install tasks/task-etcd.yaml

# Dry run (check mode)
ansible-playbook -i hosts.ini --check tasks/<task-name>.yaml

# Syntax check
ansible-playbook --syntax-check -i hosts.ini tasks/<task-name>.yaml

# Verbose output
ansible-playbook -i hosts.ini -v tasks/<task-name>.yaml  # -vv, -vvv for more
```

### Common Playbooks
```bash
# Single node init
ansible-playbook -i hosts.ini tasks/task-single-init.yaml

# HA cluster (stacked etcd)
ansible-playbook -i hosts.ini tasks/task-ha-init-mode1.yaml

# HA cluster (external etcd)
ansible-playbook -i hosts.ini tasks/task-ha-init-mode2-binetcd.yaml

# Add node
ansible-playbook -i hosts.ini tasks/task-add-node.yaml

# Add control plane
ansible-playbook -i hosts.ini tasks/task-add-control-plane.yaml

# Reset cluster
ansible-playbook -i hosts.ini tasks/task-reset.yaml
```

### Linting
```bash
# YAML lint (install: pip install yamllint)
yamllint tasks/ group_vars/ hosts.ini

# Ansible lint (install: pip install ansible-lint)
ansible-lint tasks/
```

### Helper Script
```bash
./start_job.sh etcd install   # Install etcd
./start_job.sh reset          # Reset cluster
```

## Code Style

### YAML Conventions
- **Indentation**: 2 spaces (no tabs)
- **File extension**: `.yaml` for playbooks/tasks, `.yml` acceptable
- **Document start**: Use `---` at top of playbook files
- **Line length**: Max 120 characters preferred
- **Strings**: Quote strings containing special chars; unquote simple values
- **Booleans**: Use `yes`/`no` (not `true`/`false`) for consistency

### Task Naming
- Format: `<role-name> | <descriptive action>`
- Examples: `kubeadm-init | Copy kubeadm Config file`, `Init | env init`
- Use consistent prefixes for related tasks

### Variable Naming
- `snake_case` for all variables
- Role-specific vars: prefix with role name (e.g., `etcd_data_dir`)
- Group vars in `group_vars/all` for shared configuration
- Use Jinja2 filters for transformations: `{{ var | default(value) }}`

### Imports and Roles
- Roles organized in `tasks/roles/<category>/<role-name>/`
- Use `roles:` directive in playbooks, not `include_role` unless dynamic
- Keep tasks in `tasks/main.yaml`, vars in `vars/main.yaml`
- Template files: `.j2` extension in `templates/`

### Error Handling
- Use `ignore_errors: yes` sparingly; prefer `failed_when` conditions
- Register task results with `register:` for conditional logic
- Use `changed_when:` to control change reporting
- Always handle file operations with `state: present/absent`

### Security
- Never hardcode passwords in playbooks; use Ansible Vault or vars files
- Host passwords in `hosts.ini` are acceptable for non-production
- Use `no_log: true` for sensitive task output
- Prefer `copy` with `mode:` over shell for file operations

### Idempotency
- Always design tasks to be idempotent
- Use `stat` or `command` with `creates:` to check state before actions
- Prefer Ansible modules over `shell`/`command` when available
- Use `when:` conditions to skip already-completed steps

## Testing
- Run `--check` mode for dry-run validation
- Use `--diff` to see what would change
- Test on development inventory before production
- Validate templates with `ansible-playbook --syntax-check`

## File Structure
```
/
├── ansible.cfg          # Ansible configuration
├── hosts.ini            # Inventory file
├── group_vars/all       # Global variables
├── tasks/               # Playbooks
│   ├── task-*.yaml      # Main task playbooks
│   └── roles/           # Role definitions
│       └── <role>/
│           ├── tasks/main.yaml
│           ├── vars/main.yaml
│           └── templates/
└── start_job.sh         # Helper script
```
