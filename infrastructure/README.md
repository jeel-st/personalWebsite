# Infrastruktur für joel-starkov.com

Terraform baut einen Hetzner-Server, richtet DNS bei Cloudflare ein und liefert die Website per HTTPS aus.
Auf demselben Server läuft optional die **Tischwette** (Hochzeits-App) unter `tischwette.joel-starkov.com`.

```
Besucher --HTTPS--> Cloudflare --HTTPS (Origin-Zertifikat)--> Hetzner-Server: Caddy --> Nuxt (Node.js, Port 3000)
                                                                                 └--> Tischwette (Node.js, Port 3100)
```

## Einmalig einrichten

1. **Hetzner:** Projekt anlegen → *Sicherheit* → *API-Tokens* → Token mit **Lesen & Schreiben** erstellen
2. **Cloudflare:** *Mein Profil* → *API-Tokens* → *Token erstellen* → *Benutzerdefiniertes Token* mit diesen Berechtigungen:
   - Zone → **DNS** → Bearbeiten
   - Zone → **SSL und Zertifikate** → Bearbeiten (für das Origin-Zertifikat)
   - Zone → **Zoneneinstellungen** (*Zone Settings*) → Bearbeiten (für SSL-Modus und HTTPS-Umleitung)
   - Zonenressourcen: nur `joel-starkov.com`
3. `terraform.tfvars.example` kopieren, in `terraform.tfvars` umbenennen und beide Tokens eintragen
4. Einmal initialisieren:
   ```bash
   terraform init
   ```

## Benutzen

| Was | Befehl |
|---|---|
| Vorschau, was passieren würde | `terraform plan` |
| Server hochfahren | `terraform apply` |
| Server abbauen (Zertifikat & Co. bleiben) | `terraform apply -var server_enabled=false` |
| Alles komplett löschen | `terraform destroy` |
| Neue Code-Version auf den Server bringen | `ssh root@<IP> deploy-portfolio` |
| Neue Version der Tischwette (Spielstand bleibt) | `ssh root@<IP> deploy-tischwette` |

Nach `terraform apply` braucht der Server noch **ca. 3–5 Minuten**, bis die Seite erreichbar ist
(Pakete installieren, Website bauen). Fortschritt ansehen:

```bash
ssh root@<IP> tail -f /var/log/cloud-init-output.log
```

Die IP und den fertigen SSH-Befehl zeigt `terraform output` an.

## Tischwette (Hochzeits-App)

Code: <https://github.com/jeel-st/paypal-visibility>. Das Repo muss **öffentlich** sein, der Server klont ohne Zugangsdaten.

1. In `terraform.tfvars` `tischwette_admin_token` setzen (mind. 16 Zeichen, z. B. `openssl rand -base64 24`)
   und, sobald vorhanden, `tischwette_kofi_token`.
2. Cloud-init läuft nur beim ersten Start. Damit die Tischwette auf einen schon laufenden Server kommt,
   den Server einmal neu aufbauen (die Website ist dabei ca. 5 Minuten offline, DNS passt Terraform an):
   ```bash
   terraform apply -replace='hcloud_server.web[0]'
   ```
   Danach meldet sich der Server per SSH mit einem neuen Schlüssel. Den alten Eintrag entfernen mit
   `ssh-keygen -R <IP>`.
3. `terraform output tischwette` zeigt Leinwand, Admin und die Webhook-Adresse für Ko-fi.

Zugangsdaten später ändern, **ohne** Neuaufbau (ein geänderter Wert in `terraform.tfvars` wirkt erst beim nächsten Neuaufbau):

```bash
ssh -t root@<IP> 'nano /etc/tischwette/tischwette.env && systemctl restart tischwette'
```

Logs ansehen: `ssh root@<IP> journalctl -u tischwette -f`

Der Spielstand liegt auf dem Server in `/var/lib/tischwette/state.json` und übersteht `deploy-tischwette`,
aber **keinen Neuaufbau des Servers**. Nach der Hochzeit (und vor jedem Neuaufbau) sichern:

```bash
scp root@<IP>:/var/lib/tischwette/state.json ./tischwette-backup.json
```

Nach der Hochzeit abschalten: `tischwette_enabled = false` setzen und `terraform apply` (entfernt den DNS-Eintrag;
die App selbst verschwindet beim nächsten Neuaufbau).

## Wichtig

- **`terraform.tfvars` und `*.tfstate` nie committen.** Der State enthält den privaten Schlüssel des Zertifikats.
  Beides ist per `.gitignore` ausgeschlossen.
- **Den State nicht verlieren.** Ohne ihn weiß Terraform nicht mehr, was es angelegt hat. Am besten gelegentlich sichern.
- Der Server holt den Code von **GitHub** (`main`). Lokale Änderungen müssen also gepusht sein, bevor sie auf dem Server landen.
- Hetzner berechnet auch ausgeschaltete Server. Zum Sparen den Server deshalb **abbauen**, nicht nur ausschalten.
