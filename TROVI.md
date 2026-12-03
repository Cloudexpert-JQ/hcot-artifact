# Publishing on Chameleon Trovi (author notes)

Trovi imports a public GitHub repository that contains a `trovi.json`
metadata file (RO-Crate based), generated with the Trovi client.
Source: Chameleon blog, "Importing GitHub Repositories to Trovi".

1. Install the client and sign in with your Chameleon account:
   `pip install git+https://github.com/ChameleonCloud/troviclient.git`
2. List allowed tags: `trovi tag list`
3. Generate the metadata (pick tags from the list):
   ```
   trovi artifact generate \
     --name "HCoT artifact: pre-deployment verification and a tamper-evident decision log" \
     --short-description "Nine reproducible tests of file signing, tamper rejection and log-tamper detection (hcot-cli 0.2.0)." \
     --description "CPU-only notebook and script, about one minute. Signs a file, shows tampered, unsigned and wrongly keyed files rejected, and shows edits, deletions and reordering in a hash-chained decision log detected. See README for scope and limits." \
     --author "Jamshir Qureshi:<your email>:Independent" \
     --tag <tag from trovi tag list> \
     --environment_type chameleon_jupyterlab
   ```
4. Commit and push `trovi.json`.
5. Trovi dashboard → add artifact → Import → paste the GitHub URL.
   Artifacts import as private; set visibility to Public when ready.

Do not list an employer as the author's institution.
