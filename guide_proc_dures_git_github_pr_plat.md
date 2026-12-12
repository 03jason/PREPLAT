# Mémo Technique : Git & GitHub pour le projet Préplat

Ce document regroupe toutes les procédures d'initialisation, les commandes rapides, la configuration des outils (IntelliJ, DataGrip, VS Code) et l'explication détaillée du cycle de vie Git.

---

## 1. Où se placer dans l'arborescence ? (La règle de la Racine)

Toutes les opérations Git doivent être effectuées **uniquement à la racine** de ton projet (le dossier parent le plus haut qui regroupe tout ton code), et **jamais** dans un sous-dossier comme `SQL/`.

```text
TFE - PREPLAT/                  <-- RACINE DU PROJET (Où tu lances les commandes Git)
├── .git/                       (Dossier caché géré par Git - ne jamais toucher)
├── .gitignore                  (Liste des fichiers interdits d'envoi sur GitHub)
├── README.md                   (Vitrine publique de ton projet sur GitHub)
├── SQL/                        (Tes scripts de base de données)
│   └── schema.sql
└── preplat-backend/            (Ton futur projet Java / Spring Boot)
```

---

## 2. Création et Initialisation du Repository (À faire 1 seule fois)

### Étape A : Créer le dépôt en ligne sur GitHub
1. Connecte-toi sur [GitHub.com](https://github.com) et clique sur **New repository**.
2. **Repository name :** `PREPLAT`
3. **Visibilité :** **Public** (pour que les recruteurs voient ton activité).
4. **Important :** Ne coche aucune case (`Add a README`, `Add .gitignore`, `License`) pour garder un dépôt vierge.
5. Copie l'URL HTTPS générée : `https://github.com/03jason/PREPLAT.git`

### Étape B : Préparer le dossier local et le `.gitignore`
1. Ouvre l'explorateur de fichiers dans ton dossier racine **`TFE - PREPLAT`**.
2. Clique dans la barre d'adresse en haut, tape `cmd` et valide avec **Entrée**.
3. Crée le fichier `.gitignore` (pour bloquer tes notes privées et fichiers temporaires) et le `README.md` :
   ```cmd
   echo *.docx > .gitignore
   echo *.pdf >> .gitignore
   echo .idea/ >> .gitignore
   echo .vscode/ >> .gitignore
   echo target/ >> .gitignore
   echo application-local.properties >> .gitignore
   echo # Preplat - TFE > README.md
   ```

### Étape C : Configurer ton identité et lier le projet
Dans le même terminal (à la racine `TFE - PREPLAT`), exécute :
```cmd
git init
git config --global user.name "03jason"
git config --global user.email "ton-email-github@exemple.com"
git add .
git commit -m "feat(db): initial repository setup"
git branch -M main
git remote add origin https://github.com/03jason/PREPLAT.git
git push -u origin main
```
*(Si une fenêtre de connexion s'ouvre, clique sur **Sign in with your browser** et valide).*

---

## 3. Récupérer le projet sur une autre machine (Clonage)

À faire **une seule fois** sur un nouvel ordinateur (ex. ton PC Linux) où le dossier n'existe pas encore :

* **Via le terminal (Windows ou Linux) :**
  Place-toi dans le dossier où tu ranges tes projets et tape :
  ```bash
  git clone https://github.com/03jason/PREPLAT.git
  ```
* **Via VS Code (Linux / Windows) :**
  1. Appuie sur `Ctrl + Shift + P`.
  2. Tape `Git: Clone` et valide.
  3. Clique sur **Clone from GitHub**, autorise l'accès dans le navigateur et choisis `03jason/PREPLAT`.
* **Via IntelliJ IDEA :**
  1. Menu **File > New > Project from Version Control...** (ou **Git > Clone...**).
  2. Connecte-toi via GitHub à gauche, sélectionne `PREPLAT` et clique sur **Clone**.

---

## 4. Explication des fonctionnalités Git (Le cycle de vie)

Git fonctionne en **3 zones distinctes**. Comprendre ce trajet évite 99 % des erreurs :

```text
[ 1. Dossier de travail ] ──(git add)──► [ 2. Zone de transit (Stage) ] ──(git commit)──► [ 3. Historique local ] ──(git push)──► [ 4. GitHub (En ligne) ]
```

| Action / Commande | Rôle exact | Quand l'utiliser ? |
| :--- | :--- | :--- |
| **`git status`** | Affiche l'état actuel : quels fichiers ont été modifiés, ajoutés ou supprimés, et s'ils sont prêts à être sauvegardés. | Dès que tu as un doute sur ce qui a changé. |
| **`git pull`** | Télécharge les dernières modifications depuis GitHub et les fusionne dans ton dossier local. | **OBLIGATOIRE** avant de commencer à coder, surtout si tu changes de PC. |
| **`git add`** *(Stage)* | Sélectionne les fichiers modifiés que tu souhaites inclure dans ta prochaine sauvegarde. (`git add .` sélectionne tout). | Quand tu as terminé une petite tâche propre. |
| **`git commit`** | Enregistre un "point de sauvegarde" daté et commenté **sur ton ordinateur uniquement**. GitHub ne le voit pas encore. | Juste après `git add`, avec un message clair (ex: `feat(sql): add pantry table`). |
| **`git push`** | Envoie tous tes commits locaux vers les serveurs de GitHub pour mettre à jour le dépôt en ligne. | **OBLIGATOIRE** avant d'éteindre ton ordinateur ou de changer de PC. |

---

## 5. Ajouter et envoyer des fichiers vite fait (Au quotidien)

### Méthode 1 : En ligne de commande (`cmd` ou Terminal Linux)
Toujours à la racine **`TFE - PREPLAT`** :
```bash
git pull                                     # 1. Récupérer les nouveautés (sécurité)
git add .                                    # 2. Préparer tous les fichiers modifiés/créés
git commit -m "feat(sql): update schema"     # 3. Créer le point de sauvegarde
git push                                     # 4. Envoyer sur GitHub
```

### Méthode 2 : Avec JetBrains IntelliJ IDEA
1. **Avant de coder :** Appuie sur `Ctrl + T` (ou clique sur la flèche bleue vers le bas en haut à gauche) pour faire un **Pull**.
2. **Après avoir ajouté/modifié des fichiers :**
   * Appuie sur `Ctrl + K`.
   * Coche les fichiers modifiés dans la colonne de gauche.
   * Écris ton message de commit dans la zone de texte en bas à gauche.
   * Clique sur le bouton **Commit and Push...** (et confirme dans la fenêtre suivante).

### Méthode 3 : Avec VS Code (Windows ou Linux)
1. Ouvre l'onglet **Source Control** à gauche (`Ctrl + Shift + G`).
2. **Avant de coder :** Clique sur les trois petits points `...` en haut du panneau > **Pull**.
3. **Après avoir ajouté/modifié des fichiers :**
   * Clique sur le symbole **`+`** à côté de *Changes* (équivalent de `git add .`).
   * Écris ton message dans la case *Message* en haut.
   * Clique sur la petite flèche à côté du bouton bleu **Commit** > **Commit & Push**.

### Méthode 4 : Avec JetBrains DataGrip (Fichiers SQL)
* Ne configure pas Git dans DataGrip.
* Ouvre simplement ton fichier situé dans `TFE - PREPLAT\SQL\schema.sql` via **File > Open**.
* Quand tu enregistres (`Ctrl + S`) dans DataGrip, le fichier est mis à jour sur ton disque dur : il apparaît automatiquement comme modifié dans IntelliJ et VS Code, prêt à être commité.

---

## 6. Aide-mémoire de dépannage rapide

* **J'ai oublié de faire `Push` sur Linux avant d'éteindre, et je suis sur Windows :**
  * Ne touche pas aux mêmes fichiers sur Windows. Travaille sur d'autres fichiers et pousse-les. Quand tu rallumeras Linux, fais un `Pull` (Git fusionnera les deux), puis fais ton `Commit & Push`.
* **Erreur `src refspec main does not match any` :**
  * Aucun commit n'a encore été validé en local (souvent parce que `user.name` et `user.email` n'ont pas été configurés). Configure ton identité, fais `git add .` puis `git commit`, et relance `git push -u origin main`.
* **Erreur `Authentication failed` :**
  * GitHub refuse les mots de passe classiques. Relance `git push` pour déclencher la connexion via le navigateur web, ou génère un **Personal Access Token (classic)** avec la case `repo` cochée dans les paramètres développeur de GitHub.