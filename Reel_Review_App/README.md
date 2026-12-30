# Reel approval desk

Private app for watching, commenting on and approving reels: https://claude.ai/artifact/YCRcXp4HGtGWNo2BKDDrY8
(artifact slug `fca3a5e2-8921-485e-bef6-27ac0cd13bd1`; page source: `index.html`)

The app holds **small review copies**. The full-quality file stays on the laptop and is the one that gets posted.

## The flow

| Group in the app | `status` | Who moves it on |
|---|---|---|
| Being edited | `editing` | The editing session, when it starts a reel or a round of changes |
| To review | `review` | The editing session, when a cut is ready to watch |
| Changes asked | `changes` | Set by the app when a comment is added |
| Ready to upload | `approved` | Set by the app when the reel is ticked |
| Posted | `posted` | Set by the app when a platform is marked posted |

## For the Claude session that edits on the laptop

Uses the `claude-artifacts` connector tools with the slug above.

1. **Starting a reel:** `db_write` a `reels/<id>` document with `title`, `status: "editing"`, `v: 1`, `created` and `updated` (ISO times).
2. **Cut ready:** run `make_review_copy.sh <file>`, `upload_asset` the result, then `db_write` a `merge` with `asset` (the returned `opaque_id`), `file`, `master` (name of the full-quality file), `changed` (what was edited), `status: "review"`, `updated`. The page fills in length, size, checks and thumbnail when the reel is opened.
3. **Finding work:** `db_query` `reels` where `status` is `changes`, then `notes` where `reel` is that id and `done` is false. `t` is the second in the video (`null` means the whole video), `v` the version it was written on. Set the reel to `editing` while working.
4. **Corrected cut:** as step 2, with `v` raised by 1 and the previous `{asset, poster, v}` added to the `old` list. Also set `poster: ""`, `w: 0`, `h: 0`, `dur: 0`, `light: null`, `rms: null` so the page checks the new cut. Set each fixed note to `done: true`.
5. **Captions:** `cap_instagram`, `cap_facebook`, `yt_title`, `cap_youtube`, `cap_other`.
6. **Posting:** only reels with `status: "approved"`, using the `master` file. Then set `post_instagram`, `post_facebook`, `post_youtube` or `post_other` to the ISO time, and `status: "posted"`.

Never set `approved` from a session: that tick belongs to the owner. Every write to an existing document needs its `ifVersion`.
