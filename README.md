<img width="585" height="427" alt="Logo_GHOST-removebg-preview" src="https://github.com/user-attachments/assets/c7a02d28-9070-4135-99b7-594316601468" />

# 👻 Ghost OS (Purple Team Edition)

![Debian Base](https://img.shields.io/badge/Based%20on-Debian-A81D33?style=for-the-badge&logo=debian)
![Desktop](https://img.shields.io/badge/Desktop-XFCE%20%7C%20i3wm-4682B4?style=for-the-badge)
![AI](https://img.shields.io/badge/AI-Ghost%20Intelligence-8A2BE2?style=for-the-badge)
[![Build ISO](https://github.com/Pedroskky/ghost-os/actions/workflows/build-iso.yml/badge.svg)](https://github.com/Pedroskky/ghost-os/actions/workflows/build-iso.yml)
![Latest Release](https://img.shields.io/github/v/release/Pedroskky/ghost-os?style=for-the-badge&color=8A2BE2)

**Ghost OS** es una distribución de Linux ligera y optimizada, diseñada específicamente para entornos de ciberseguridad **Purple Team** (Red Team + Blue Team).

Construida desde cero sobre una base mínima de Debian, Ghost OS integra las mejores herramientas para auditorías de red, seguridad ofensiva y respuesta ante incidentes, consumiendo la menor cantidad de recursos posibles. Y es la **primera distro de pentesting con IA nativa y privacy-first**.

## 🚀 Características Principales
* **IA Integrada (Privacy-first):** Asistente **Ghost Intelligence** (`ghost-ai`) con **Ollama y el modelo local llama3.2:1b ya preinstalados** — funciona out-of-the-box, incluso sin internet. Los datos de tu auditoría nunca salen del equipo.
* **Identidad propia (tipo Kali):** usuario live `ghost`, sistema reportado como **Ghost OS** en `os-release`, menú de arranque y consola — nada de "Debian Live user".
* **Ligero y Rápido:** Entorno gráfico dual con XFCE y el gestor de ventanas i3wm.
* **Arsenal Completo:** Herramientas preinstaladas de repositorios de Kali Linux y Debian.
* **DevSecOps Ready:** Docker, Docker Compose, Terraform y Trivy preinstalados.
* **Listo para Creadores:** Incluye OBS Studio preconfigurado para grabar auditorías o tutoriales.
* **Live o Instalable:** Úsalo directamente desde un USB/VM en modo Live o instálalo permanentemente.
* **CI Automático:** Cada release se construye y publica automáticamente con GitHub Actions (live-build sobre Debian).

## 📥 Descarga

Descarga la última ISO estable desde [**Releases**](https://github.com/Pedroskky/ghost-os/releases/latest).

> **v1.5.0** — `ghost-os-1.5.0-amd64.iso` (~2.2 GB). Como supera el límite de 2 GiB por archivo de GitHub, se publica dividida en partes.
>
> 🆕 **v1.6.0 (en camino):** identidad Ghost total + **IA (Ollama + modelo local) preinstalada**. La ISO crece a ~4.5 GB y se publicará en 3 partes (se unen igual, con `cat`).

**Cómo unirla en un solo ISO** (Linux, WSL o Git Bash):

1. Descarga los archivos `.part-*` y el `.sha256` de la release.
2. Únelos y verifica la integridad:

```bash
cat ghost-os-<versión>-amd64.iso.part-* > ghost-os-<versión>-amd64.iso
sha256sum -c ghost-os-<versión>-amd64.iso.sha256   # debe responder: OK
```

**Grabar en USB booteable:**

```bash
sudo dd if=ghost-os-<versión>-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

> ⚠️ Sustituye `/dev/sdX` por tu USB real (`lsblk` para identificarlo). Se borra todo su contenido.

**Credenciales del live (v1.6.0+):** usuario `ghost` · contraseña `live` (arranque con sesión automática).

### Requisitos de VM (VirtualBox / VMware / QEMU)

| Recurso | Mínimo | Recomendado |
|---|---|---|
| RAM | 4 GB | 8 GB |
| CPU | 2 vCPU | 4 vCPU (VT-x/AMD-V activado) |
| Disco | 30 GB dinámico | 40 GB |
| Red | NAT | NAT / Bridge (ghost-ai necesita red) |
| Video | 128 MB | VMSVGA |

> 💡 El modelo preinstalado (`llama3.2:1b`) funciona cómodo con 4 GB de RAM. Con 8 GB puedes bajar `llama3.2:3b` para mejor calidad.

## 🤖 Ghost Intelligence — la IA que vive en tu distro

`ghost-ai` es el asistente de ciberseguridad de línea de comandos de Ghost OS, con una especialidad para cada fase de la auditoría:

| Modo | Especialidad |
|---|---|
| `general` | Consultas técnicas de ciberseguridad |
| `recon` | Interpretación de salidas de nmap, wireshark, whatweb |
| `web` | Auditoría web (ffuf, sqlmap, burp, cabeceras HTTP) |
| `forensics` | Análisis de logs, IOCs, mapeo a MITRE ATT&CK |
| `report` | Redacción de reportes ejecutivos profesionales |

### El gancho: privacidad radical
Por defecto, Ghost Intelligence funciona contra un modelo **local**: Ollama corre como servicio del sistema y `llama3.2:1b` viene **incluido en la ISO**. En una auditoría real, bajo NDA, los datos del cliente **nunca salen de tu máquina** — ni siquiera al primer arranque, porque no necesitas descargar nada. Es el diferenciador de Ghost OS frente a Kali y Parrot.

### Ejemplos de uso
```bash
# ¿Qué dice realmente este escaneo?
sudo nmap -sV -O objetivo | ghost-ai explain --mode recon

# Consulta puntual con contexto desde un archivo
ghost-ai ask "¿Qué riesgos ves aquí?" --mode recon --file scan.txt

# Convierte notas crudas de la auditoría en texto de reporte ejecutivo
ghost-ai report < mis-notas.txt > seccion-reporte.md

# Diagnóstico del entorno IA
ghost-ai doctor
```

### El modelo local ya viene preinstalado
```bash
# Ollama arranca como servicio del sistema; compruébalo:
ghost-ai doctor

# (Opcional) Un modelo más potente si tu VM tiene 8 GB de RAM:
ollama pull llama3.2:3b
ghost-ai setup    # cambia el modelo (o edita ~/.config/ghost-ai/config.json)
```

> En versiones anteriores a v1.6.0 la IA se activaba a mano:
> `curl -fsSL https://ollama.com/install.sh | sh && ollama pull llama3.2`

## 🛠️ Herramientas Incluidas
* **Redes y Reconocimiento:** Nmap, Wireshark, tcpdump, bettercap.
* **Ataque (Red Team):** Metasploit Framework, SQLMap, FFUF, Hydra, John The Ripper.
* **Defensa y Forense (Blue Team):** Autopsy, chkrootkit, Suricata.
* **IA Integrada:** Ghost Intelligence (`ghost-ai`) + Ollama + modelo local llama3.2:1b (100% local, preinstalado).
* **DevSecOps:** Docker, Docker Compose, Terraform, Trivy.

## ⚠️ Aviso Legal
Ghost OS ha sido creado estrictamente para fines **EDUCATIVOS** y **AUDITORÍAS AUTORIZADAS**. El uso de estas herramientas para atacar infraestructuras sin consentimiento previo y por escrito es ilegal. El creador no se hace responsable del mal uso de este sistema.

---

## ☕ Apoya este proyecto
Si Ghost OS te ha sido útil en tu aprendizaje o trabajo diario, considera apoyar el desarrollo continuo de este proyecto. Tu aporte me permite mantener el sistema actualizado, crear tutoriales y añadir nuevas herramientas.

[![PayPal](https://img.shields.io/badge/Dona_un_café-PayPal-00457C?style=for-the-badge&logo=paypal)](https://www.paypal.com/ncp/payment/9KLWNZNDG3T6S)

**O a través de Criptomonedas:**
* **USDT (Red TRC20):** `TAjf6kWepCwwSbRyseoeZ922C9fysKrGW2`
* **Binance Pay (Alias):** `Pedroskky26`

---
*Desarrollado por [Pedroskky](https://github.com/Pedroskky) — Cibertech-AI*
