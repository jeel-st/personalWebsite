# --- Zugangsdaten (kommen aus terraform.tfvars, die nie ins Git-Repo darf) ---

variable "hcloud_token" {
  description = "Hetzner Cloud API-Token (Lesen & Schreiben)"
  type        = string
  sensitive   = true
}

variable "cloudflare_api_token" {
  description = "Cloudflare API-Token mit den Rechten Zone: DNS, SSL und Zertifikate, Zoneneinstellungen (jeweils Bearbeiten)"
  type        = string
  sensitive   = true
}

# --- Server an/aus ---

variable "server_enabled" {
  description = "true = Server und DNS-Einträge existieren, false = Server ist abgebaut (Zertifikat, Firewall usw. bleiben bestehen)"
  type        = bool
  default     = true
}

# --- Domain ---

variable "domain" {
  description = "Hauptdomain der Website, www. wird automatisch mit eingerichtet"
  type        = string
  default     = "joel-starkov.com"
}

# --- Server ---

variable "location" {
  description = "Hetzner-Standort: nbg1 (Nürnberg) oder fsn1 (Falkenstein)"
  type        = string
  default     = "nbg1"
}

variable "server_type" {
  description = "Hetzner-Servertyp (cx23: 2 vCPU, 4 GB RAM). Verfügbare Typen: https://www.hetzner.com/cloud"
  type        = string
  default     = "cx23"
}

variable "image" {
  description = "Betriebssystem des Servers"
  type        = string
  default     = "ubuntu-24.04"
}

variable "ssh_public_key_path" {
  description = "Pfad zu deinem öffentlichen SSH-Schlüssel"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_allowed_ips" {
  description = "IP-Bereiche, die sich per SSH verbinden dürfen. Am sichersten: nur deine eigene IP, z. B. [\"1.2.3.4/32\"]"
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
}

# --- Code der Website ---

variable "repo_url" {
  description = "Git-Repository, aus dem der Server die Website holt"
  type        = string
  default     = "https://github.com/jeel-st/personalWebsite.git"
}

variable "repo_branch" {
  description = "Branch, der auf dem Server läuft"
  type        = string
  default     = "main"
}

variable "app_dir" {
  description = "Unterordner im Repository, in dem das Nuxt-Projekt liegt"
  type        = string
  default     = "portfolio"
}

# --- Tischwette (Hochzeits-App, läuft als zweite App auf demselben Server) ---

variable "tischwette_enabled" {
  description = "true = Tischwette läuft unter tischwette_subdomain.domain mit auf dem Server"
  type        = bool
  default     = true
}

variable "tischwette_subdomain" {
  description = "Subdomain der Tischwette, z. B. \"tischwette\" ergibt tischwette.joel-starkov.com"
  type        = string
  default     = "tischwette"
}

variable "tischwette_repo_url" {
  description = "Git-Repository der Tischwette (muss öffentlich sein, der Server klont ohne Zugangsdaten)"
  type        = string
  default     = "https://github.com/jeel-st/paypal-visibility.git"
}

variable "tischwette_repo_branch" {
  description = "Branch der Tischwette, der auf dem Server läuft"
  type        = string
  default     = "main"
}

variable "tischwette_admin_token" {
  description = "Passwort für die Admin-Seite der Tischwette (mind. 16 Zeichen, keine Leerzeichen)"
  type        = string
  sensitive   = true
  default     = ""

  validation {
    condition     = !var.tischwette_enabled || can(regex("^\\S{16,}$", var.tischwette_admin_token))
    error_message = "tischwette_admin_token muss mindestens 16 Zeichen ohne Leerzeichen haben (die Admin-Seite ist öffentlich erreichbar)."
  }
}

variable "tischwette_kofi_token" {
  description = "Verification Token aus Ko-fi (Settings → API → Webhooks). Leer = Ko-fi aus, nur Testzahlungen"
  type        = string
  sensitive   = true
  default     = ""

  validation {
    condition     = can(regex("^\\S*$", var.tischwette_kofi_token))
    error_message = "tischwette_kofi_token darf keine Leerzeichen oder Zeilenumbrüche enthalten."
  }
}

variable "tischwette_display_hint" {
  description = "Hinweis unten auf der Leinwand, z. B. \"ko-fi.com/brautpaar · in die Nachricht: Tisch 7\""
  type        = string
  default     = ""

  validation {
    condition     = !can(regex("[\\r\\n]", var.tischwette_display_hint))
    error_message = "tischwette_display_hint muss einzeilig sein."
  }
}
