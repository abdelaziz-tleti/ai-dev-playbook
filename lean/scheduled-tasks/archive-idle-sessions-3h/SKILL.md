---
name: archive-idle-sessions-3h
description: Archive les sessions Claude Code locales inactives depuis plus de 3h pour couper la consommation
---

Tâche de maintenance. Réponds en une ligne max, sans commentaire.
1. Charge les outils via ToolSearch: "select:mcp__ccd_session_mgmt__list_sessions,mcp__ccd_session_mgmt__archive_session".
2. Appelle list_sessions avec limit=100 (sans include_archived).
3. Pour chaque session qui remplit TOUTES ces conditions, appelle archive_session (session_id + label + reason "inactive >3h"):
   - live == true
   - isRunning == false et state est "idle" ou "needs_input" (jamais "working", jamais "failed")
   - pinned != true
   - lastActivityAt plus ancien que 3 heures par rapport à l'heure actuelle (vérifie avec Bash `date -u`)
4. N'archive jamais une session qui travaille ou qui est épinglée. Ne supprime rien (jamais delete_session). Si archive_session refuse une session pour une autre raison que celle du point 7, passe à la suivante sans réessayer.
5. Termine par: "N session(s) archivée(s): titres".
6. Dernière action: archive ta propre session avec archive_session session_id "self".
7. Si le classifieur du mode auto répond qu'un hook a modifié l'entrée de l'appel, refais l'appel UNE seule fois, en réponse seule, avec exactement l'entrée citée dans l'erreur. Si refusé à nouveau, ne réessaie pas et écris "auto-archivage refusé" dans ta ligne finale.