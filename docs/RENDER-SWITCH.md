# Moving the live game to the "emberfall" Render service

Today the live game runs on a Render service called **mikes-rpg**
(`https://mikes-rpg.onrender.com`). We're making a new service called **emberfall** next to it.
The old one keeps running until the new one works, so players never lose the game.

Both services use the **same database** (Neon), so every account, character and farm carries over.
Nothing is copied and nothing is erased.

## Part 1: Mike makes the new service (about 10 minutes, works on a phone)

1. Open **dashboard.render.com** and sign in.
2. Tap the old service **mikes-rpg**, then **Environment** in its menu. Keep this tab open: you'll
   copy two secret values from here (tap the eye icon to show each one):
   `DATABASE_URL` and `ADMIN_PASSWORD`.
3. Go back to the dashboard. Tap **+ New**, then **Web Service**.
4. Pick the GitHub repository **mnstoddard/mikes-rpg**.
5. Fill in the form:
   - **Name:** `emberfall`
   - **Region:** the same region the old service uses (it's shown on the old service's page).
   - **Branch:** `main`
   - **Language / Runtime:** Node
   - **Build Command:** `npm ci --include=dev && npm run build`
   - **Start Command:** `npm start`
   - **Instance Type:** Free
6. Under **Environment Variables**, add three:
   - `NODE_VERSION` = `22`
   - `DATABASE_URL` = paste the value from the old service
   - `ADMIN_PASSWORD` = paste the value from the old service
7. Under **Advanced**: set **Health Check Path** to `/health`, and leave **Auto-Deploy** on.
8. Tap **Deploy Web Service**. The first build takes about 5 to 10 minutes. Wait until it says **Live**.
9. At the top of the new service's page is its address. If nobody else on Render took the name it's
   `https://emberfall.onrender.com`; if it was taken, Render adds a few letters
   (like `https://emberfall-x7k2.onrender.com`). Open it, log in with your normal account, and
   check your character is there.
10. **Send Claude that exact address.**

## Part 2: Claude points everything at the new address

One small pull request:

- `godot/scripts/app/main.gd`: set `DEFAULT_SERVER` to `wss://<new address>/json`. The old address
  is already in `OLD_SERVERS`, so app players who remembered it are moved to the new one by
  themselves.
- `render.yaml`: rename the service to `emberfall`.
- Check the docs for any address that still says `mikes-rpg.onrender.com` and update it.
- New version number and history entry as usual.

The web game needs no change: it always talks to the server it was loaded from.

## Part 3: Mike turns off the old service (after a day or two of the new one working)

Two live servers on one database can trip over each other if someone plays on both at once, so
don't leave both running for long.

1. Open the old **mikes-rpg** service, then **Settings**.
2. Scroll to the bottom and tap **Suspend Web Service**. (Suspend, not Delete: it can be turned
   back on if anything is wrong.)
3. A week later, if all is well, you can **Delete** it from the same place.

Tell anyone who plays the new address. Bookmarks to the old one stop working once it's suspended.

## Also worth checking while you're in Render

- If there's an old **3D preview** or **dev** service left over from earlier tests and you don't use
  it any more, suspend it the same way.
- `render.yaml` still says `mikes-rpg` on purpose. If the old service was made as a Render
  "Blueprint", renaming it there early could make Render build a second, half-set-up service by
  itself. Claude renames it in Part 2, once your new service exists.
