# SAD: Seguretat i Alta Disponibilitat (MP0378)

Apunts de les activitats d'ASIX2. Cada pàgina explica els passos i, en requadres vermells, el que encara falta o cal corregir a l'entrega.

| Activitat | Apunts | Estat de l'entrega |
|---|---|---|
| RA1 A1 | [Hardening d'accés](RA1/a1-hardening-acces.html): contrasenyes, bloqueig i auditoria a Windows i Linux | Feta, amb valors per corregir i captures pendents |
| RA1 A3 | [Criptografia aplicada](RA1/a3-criptografia-aplicada.html): hash, GPG, VeraCrypt, BitLocker, LUKS i Apache amb TLS | Feta, amb proves i captures pendents |
| RA2 A1 | [Hardening de Windows Server](RA2/a1-hardening-windows.html): 25 regles del CIS Benchmark i serveis | Gairebé completa |
| RA2 A2 | [Hardening de Linux](RA2/a2-hardening-linux.html): guia de les 25 regles, Lynis i GRUB | Pendent: només hi ha l'enunciat |

[`RA2/codi/comprova-hardening.sh`](RA2/codi/comprova-hardening.sh) comprova les regles de la RA2 A2 en un servidor Ubuntu o Debian. Només llegeix, no canvia res: `sudo bash comprova-hardening.sh`.

Per veure els apunts, descarrega el repositori i obre els `.html` amb el navegador.
