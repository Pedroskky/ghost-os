# Guía de uso de Ghost Intelligence (ghost-ai)

**Ghost OS** · Guía de campo para ir probando mientras auditas.

Ghost Intelligence es el asistente de IA integrado en Ghost OS. Por defecto trabaja **100 % en local** (Ollama): los datos de tu auditoría nunca salen de la máquina. Sirve para interpretar salidas de nmap u OpenVAS, analizar logs, redactar reportes ejecutivos y resolver dudas técnicas sin salir de la terminal.

---

## 1. Requisitos (RAM)

| Componente | Mínimo | Recomendado |
| --- | --- | --- |
| RAM (VM VirtualBox) | 2 GB (funciona, pero la primera respuesta tarda) | 4 GB o más |
| vCPU | 1 | 2 |
| Espacio del modelo | ~1,3 GB (llama3.2:1b) | — |

- La **primera** vez que llamas a `ghost-ai`, Ollama carga el modelo a RAM (pide ~2 GB libres): puede tardar de 30 a 60 segundos. Las llamadas siguientes (dentro de ~5 minutos) responden mucho más rápido porque el modelo ya está en memoria.
- Con poca RAM: cierra aplicaciones pesadas del host y dentro de la VM no dejes herramientas abiertas que no uses.
- Comprueba tu memoria con `free -h` (columna `disponible`).

## 2. Primeros pasos

```bash
ghost-ai setup     # solo la primera vez (backend local por defecto)
ghost-ai doctor    # diagnostico: prompts, config, Ollama y modelo
ghost-ai modes     # lista de especialidades
ghost-ai --version
```

## 3. Comandos

| Comando | Qué hace |
| --- | --- |
| `ghost-ai ask "pregunta"` | Consulta directa, con `--mode` y `--file` opcionales |
| `ghost-ai "pregunta"` | **Atajo nuevo (v1.6.2):** si no pones subcomando, se interpreta como `ask` |
| `comando | ghost-ai explain` | Explica la salida que le llegue por pipe (nmap, logs, etc.) |
| `ghost-ai explain --file salida.txt` | Igual, pero leyendo desde un archivo |
| `ghost-ai report < notas.txt > informe.md` | Convierte notas crudas en texto de reporte profesional (`--lang es`) |
| `ghost-ai modes` | Lista las especialidades disponibles |
| `ghost-ai doctor` | Diagnóstico completo del entorno IA |
| `ghost-ai setup` | Configura backend (local Ollama o nube compatible OpenAI) |

## 4. Modos (`--mode`)

| Modo | Especialidad |
| --- | --- |
| `general` | Consultas generales de ciberseguridad (por defecto en `ask`) |
| `recon` | Análisis de reconocimiento: nmap, wireshark, whatweb (por defecto en `explain`) |
| `web` | Auditoría web: ffuf, sqlmap, burp, cabeceras HTTP |
| `forensics` | Forense y Blue Team: logs, suricata, IOCs |
| `report` | Redacción de reportes ejecutivos |

## 5. Flujo de trabajo típico

### 5.1 Analizar un nmap de vulnerabilidades

```bash
sudo nmap -sV --script vuln 192.168.1.10 -oN nmap.txt
ghost-ai explain --mode recon --file nmap.txt
```

o directamente por pipe:

```bash
sudo nmap -sV --script vuln 192.168.1.10 | ghost-ai explain
```

### 5.2 Analizar un informe de OpenVAS

El contexto que maneja el modelo local es de unas **3.000 palabras**: un XML de OpenVAS completo no cabe. Filtra antes:

```bash
# Exporta CSV desde Greenbone, o filtra el XML a lo esencial:
grep -E "<name>|<severity>|<description>" informe.xml > hallazgos.txt
ghost-ai explain --mode forensics --file hallazgos.txt
```

### 5.3 Forense rápido de logs

```bash
tail -n 300 /var/log/auth.log | ghost-ai explain --mode forensics
```

### 5.4 Reporte ejecutivo en español

```bash
ghost-ai report --lang es --file hallazgos.txt > informe-ejecutivo.md
```

### 5.5 Consultas sueltas

```bash
ghost-ai "¿que diferencia hay entre un escaneo SYN y uno TCP completo?"
ghost-ai ask "resume los riesgos" --mode recon --file nmap.txt
```

## 6. Privacidad

- **Modo local (por defecto):** el modelo corre con Ollama dentro de la máquina. Nada sale del equipo: apto para auditorías bajo NDA.
- **Modo nube (opcional):** si configuras una API compatible con OpenAI en `ghost-ai setup`, la herramienta te avisará con un banner de privacidad cada vez que lo uses, porque los datos salen del equipo.

## 7. Portapapeles compartido Windows <-> VM (VirtualBox)

Desde **v1.6.2** el ISO trae las Guest Additions de VirtualBox (paquetes `virtualbox-guest-utils` y `virtualbox-guest-x11`): al iniciar la sesión gráfica se levanta `VBoxClient` y el portapapeles queda listo. Solo falta activarlo en VirtualBox:

1. VM encendida: menú **Dispositivos → Portapapeles compartido → Bidireccional**.
2. Copia en Windows (Ctrl+C) y pega en la VM (Ctrl+Shift+V en terminal, o Ctrl+V en el resto).

Si estás en una sesión live anterior a v1.6.2 y quieres el portapapeles sin esperar al nuevo ISO:

```bash
sudo apt update
sudo apt install -y virtualbox-guest-x11 virtualbox-guest-utils
# cierra sesion y vuelve a entrar (o ejecuta: VBoxClient --clipboard &)
```

Nota: para **carpetas compartidas** (arrastrar archivos) hace falta el módulo `vboxsf` (DKMS); se estudia para una versión futura. Mientras tanto, lo cómodo es pasar archivos por `scp`/un USB o pegar texto plano con el portapapeles.

## 8. Solución de problemas

| Síntoma | Qué revisar |
| --- | --- |
| `ghost-ai doctor` falla | Mira cada línea: prompts, config, servicio, modelo |
| Ollama no responde | `systemctl status ollama --no-pager` |
| La primera respuesta tarda mucho | Normal: está cargando el modelo a RAM (~2 GB libres) |
| Timeout con reintento | El script reintenta solo a los 6 s; si vuelve a fallar, mira RAM con `free -h` |
| Respuestas lentas siempre | Sube la RAM de la VM a 4 GB o cierra apps del host |
| El modelo no está | `ollama pull llama3.2:1b` |

## 9. Probar una versión nueva del ISO

Las releases publican el ISO troceado (`*.part-00`, `*.part-01`, ...) con su `sha256`. Para unirlo:

```bash
cd /mnt/c/Users/pedro/Downloads
cat ghost-os-1.6.2-amd64.iso.part-* > ghost-os-1.6.2-amd64.iso
sha256sum -c ghost-os-1.6.2-amd64.iso.sha256
```

(El comodín con el nombre completo de la versión evita mezclar partes de releases viejas; se unen en orden alfabético, que es el correcto.)
