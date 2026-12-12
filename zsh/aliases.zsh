# Git
alias branch='git branch --show-current'

# GitHub
alias ghwho='ssh -T git@github.com'

# Docker
alias dps='docker ps'
alias dpss="docker ps --format 'table {{.Names}}\t{{.Label \"com.docker.compose.service\"}}\t{{.Label \"com.docker.compose.project\"}}\t{{.Status}}\t{{.Ports}}'"
alias dpsa='docker ps -a'
alias dexec='docker exec -it'
alias dstop='docker stop'
alias dstopall='docker ps -q | xargs -r docker stop'
alias dstats='docker stats'

# Docker Compose
alias dcls='docker compose ls'
alias dcup='docker compose up -d'
alias dcstop='docker compose stop'
alias dcdown='docker compose down'
alias dcl='docker compose logs'
alias dclf='docker compose logs -f'
alias dcupf='docker compose up -d && docker compose logs -f'
