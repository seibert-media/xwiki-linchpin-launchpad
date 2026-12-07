# xwiki-linchpin-launchpad

A small **Linchpin Launchpad** on XWiki: a tile directory of links to external
tools, with per-user favourites, mandatory and recommended apps, category and
text filter, group-restricted tiles, an `{{apps/}}` macro for any page, a
suggestion inbox, bulk edit, a nightly link check and an admin section.

It is built entirely from wiki pages — classes, records, Velocity sheets, a
wiki macro, UI extension objects and one Groovy scheduler job. **No Java, no
build, no extension JAR.** The artifact is `launchpad.xar`, installable through
the Extension Manager or the Import section.

Grown out of a one-day spike on XWiki 17.10.14 and extended on 2026-10-26.
The feature inventory of the original product and the platform findings behind
it are kept separately; this repository holds the app and the decisions about
it.

Tested on XWiki **17.10.14** (minimum) and **18.4.2**. Licensed under the
**LGPL 2.1** (see [LICENSE](LICENSE)).

## Install

Two paths. The Extension Manager path is the one to use for anything that will
be upgraded later.

### A. Extension Manager (recommended)

1. Lay the XAR out as a Maven repository:
   `bash scripts/make-repo.sh /some/dir` writes
   `group/seibert/launchpad/launchpad/<version>/launchpad-<version>.{xar,pom}`
   and `maven-metadata.xml`, taking version and id from `package.xml`.
2. Make the instance know that directory: `extension.repositories` in
   `xwiki.properties` (`launchpad:maven:file:///some/dir`, and repeat the
   default repositories, the key replaces the list), or at runtime from a
   Groovy page with programming right.
   A Java system property does **not** work for this key. On the Docker image
   the file lives in the permanent directory.
3. Administration → Extensions, search `group.seibert.launchpad:launchpad`, install
   on the wiki. Or from a page:
   `$services.extension.install('group.seibert.launchpad:launchpad', '<version>', 'wiki:xwiki')`.
4. Later versions are upgrades: records are migrated, pages you edited are
   merged three-way, uninstall removes the pages you did not touch.

### B. Import section (quick look)

Administration → Import
(`/bin/admin/XWiki/XWikiPreferences?section=Import`), upload `launchpad.xar`,
import with **Import as a backup package** left unticked. The importing user
becomes the author of every page; the required-rights objects in the XAR then
cap what each page may execute regardless of that author.

Two things to know about this path (checked on 17.10.14, 2026-10-26, details in
the findings repository): it registers the extension only if a
configured repository can resolve the id, and the **first Extension Manager
upgrade after such an import overwrites pages you edited** instead of merging
them. If you imported and then edited, uninstall and reinstall through A before
the next release.

### After either path

- Open `Launchpad.WebHome`. "Launchpad" also appears in the Applications panel
  and, by default, as a link in the page header.
- **Administration → Other → Launchpad**: days an app counts as new (21),
  header link on/off, suggestions on/off, links to the admin pages, and the
  **link check**: click *Schedule nightly link check* once. The XAR ships the
  job unscheduled; the button stores the clicking admin as the job's context
  user and registers it with the scheduler. *Run now* runs it immediately.
- The "My apps" sidebar panel is in the XAR but not in the panel layout, which
  is a wiki preference: add `Launchpad.Code.MyAppsPanel` under Administration → Look &
  Feel → Panels (or to `rightPanels` in `XWiki.XWikiPreferences`).
- To add an app: **Create** on any page, pick **Launchpad app**, fill the form.
  The dialog suggests `Launchpad` as the location; only administrators may edit
  there (the space carries an edit right for `XWikiAdminGroup`), everyone else
  uses *Suggest an app*.
- For an image icon: attach an image (PNG, SVG, JPG, GIF) to the app's page
  and put its file name into the **Icon** field; the form lists the page's
  attachments under the field. Without a matching attachment the field is
  shown as text, so an emoji or a letter still works.

The XAR installs into the application space **`Launchpad`**: the directory is
`Launchpad.WebHome`, the records sit next to it (`Launchpad.Jira.WebHome`),
the technical pages are hidden under **`Launchpad.Code`** — XWiki's own
convention for applications. Version 0.2.0 used a flat space called `Spike`;
0.3.0 ships `Launchpad.Code.MigrateFromSpike` for the one-time move of the
data.

## What is in the XAR

| Page | What it is |
|---|---|
| `Launchpad.WebPreferences` | Space rights: edit for `XWiki.XWikiAdminGroup` only. Without it every registered user may edit every record (XWiki's default) |
| `Launchpad.Code.AppClass` | The app record: title, url (validated, must start with `http://` or `https://`), description, icon, category, label, visibleGroups (Groups picker), mandatory, recommended, recommendedFor (departments), linkStatus (written by the link check); carries the sheet bindings |
| `Launchpad.Code.AppSheet` | The class sheet: tile preview plus the edit form with the `xvalidate` field and the validation message, applied to every page with an `AppClass` object |
| `Launchpad.Code.AppTemplate`, `Launchpad.Code.AppTemplateProvider` | Hidden template page and the Create dialog entry "Launchpad app" |
| `Launchpad.Jira.WebHome`, `Launchpad.Confluence.WebHome`, `Launchpad.MOCO.WebHome`, `Launchpad.SecretBoard.WebHome`, `Launchpad.GitLab.WebHome` | Sample apps, one page each; Confluence is recommended, MOCO is mandatory and recommended for the department "Finance", Secret Board carries a page right (view for admins only), GitLab an attached icon and tags |
| `Launchpad.Code.Tiles` | The tile grid: XWQL over every page with an `AppClass` object, filters (`my`, `recommended`, `mandatory`), favourites, badges, link-check marker, tags, likes, "new" marker |
| `Launchpad.WebHome` | The directory page: search box, filter and category links, admin links, suggest link, `{{include reference="Launchpad.Code.Tiles" /}}` |
| `Launchpad.AppList` | Admin list of all records as Live Data on `Launchpad.Code.AppClass` |
| `Launchpad.BulkEdit` | Admin form: tick apps, tick fields, set category, label, groups, departments, mandatory, recommended at once |
| `Launchpad.Code.ConfigClass`, `Launchpad.Code.Config` | Settings class and the settings page with the `XWiki.ConfigurableClass` object that makes the admin section |
| `Launchpad.Code.LinkCheckJob`, `Launchpad.Code.LinkCheck` | The scheduler job (Groovy, cron `0 0 3 * * ?`, HEAD request per URL, writes `linkStatus`) and the page with its schedule/run/unschedule buttons, included in the admin section |
| `Launchpad.Code.HeaderLink` | `XWiki.UIExtensionClass` on `template.header.after`: the Launchpad link in the header, switchable in the settings |
| `Launchpad.Code.ApplicationsPanelEntry` | `XWiki.UIExtensionClass` object: "Launchpad" in the Applications panel |
| `Launchpad.Code.MyAppsPanel` | `Panels.PanelClass` object: the user's favourites as a sidebar panel |
| `Launchpad.Code.FavoriteClass`, `Launchpad.Code.Favorite`, `Launchpad.Code.StarScript` | Favourite object (on the user's page), the star target, the no-reload toggle |
| `Launchpad.Code.FormScript` | `XWiki.JavaScriptExtension` for the edit form: title required, URL pattern, message before the AJAX save (the server-side `xvalidate` check stays as backstop) |
| `Launchpad.Code.UserPrefsClass`, `Launchpad.Preferences`, `Launchpad.Code.ProfileTab` | The user's department, the form that saves it on the user page, and the "Launchpad" tab in the user profile (`XWiki.UIExtensionClass` on the profile menu) |
| `Launchpad.Code.SuggestionClass`, `Launchpad.Suggestions.WebHome`, `Launchpad.Suggestions.WebPreferences` | Suggestion record, the page with the form for users and the inbox with publish/reject for admins, and the space right that lets every registered user create a suggestion |
| `Launchpad.Code.AppsMacro` | The wiki macro `{{apps filter="…" category="…"/}}`, `filter` is `my`, `recommended` or `mandatory` |
| `Launchpad.Code.StyleSheet` | The styles: a `XWiki.StyleSheetExtension` object, loaded on demand |
| `Launchpad.Code.Translations` | `XWiki.TranslationDocumentClass` bundle, keys `launchpad.*`, `admin.Launchpad`, the profile tab label; with a German variant |
| `Launchpad.Bookmarks` | Velocity page that serves all apps as a Netscape bookmark file via `/bin/get/Launchpad/Bookmarks` |
| `Launchpad.Code.MacroTest` | Two macro calls, the smoke test |
| `Launchpad.Code.WebHome` | Hidden home of the technical pages, a one-line description |
| `Launchpad.Code.MigrateFromSpike` | One-time migration page for installations of 0.2.0: copies objects of the old `Spike.*` classes to the new ones |

Every page with a script carries a `XWiki.RequiredRightClass` object and the
enforce flag: `script` for the Velocity pages and the panel, `wiki_admin` for
the UI extensions, the translation bundle and the wiki macro, `programming`
for the Groovy job and for the page that schedules it. 19 objects.

`pages/` holds the page **sources** as plain text for reading and review. They
are generated from the XAR; the XAR is the source of truth. Class pages and
record pages have no content — their definitions are objects, which is why they
look empty there. Bodies that live in objects are extracted separately:
`AppsMacro.code.wiki`, `StyleSheet.css`, `StarScript.js`,
`MyAppsPanel.content.wiki`, `HeaderLink.uix.wiki`, `ProfileTab.uix.wiki`,
`LinkCheckJob.groovy`, `Config.code.wiki`. Template provider, sheet bindings,
rights, required rights, the job's cron and the translation registration are
objects too; read them in the XAR's XML.

## Three things to know before extending it

1. **A macro parameter does not reach an `{{include}}`.** The macro code sets the
   value in the Velocity context first; the included page reads it from there.
   The working shape is in `Launchpad.Code.AppsMacro`'s `code` property.
2. **Group-restricted tiles are hidden, not protected.** Rights in XWiki are per
   page, not per object or row. If a tile must not be *readable*, its record
   needs a page right, like `Launchpad.SecretBoard.WebHome`.
3. **The markup lives inside `{{html}}…{{/html}}`.** Velocity output is parsed as
   wiki syntax, so bare HTML would render as text. The rights that matter are
   the `{{velocity}}` macro's, and with the enforce flag on they are capped by
   the page's `RequiredRightClass` level, whoever imported.

## Marketplace packaging

The XAR is prepared for a listing on the XWiki marketplace (store.xwiki.com):

- [LICENSE](LICENSE) holds the LGPL 2.1 text; the POM declares the same license.
- `scripts/make-repo.sh` writes a POM next to the XAR that depends on
  `com.xwiki.licensing:application-licensing-licensor-api` (override the version
  with `LICENSING_VERSION`, set it empty to omit it for local installs).
  Declaring the dependency marks the extension as
  licensed: without a license the XAR pages are locked, with a valid license
  they are read-only. There is no Java code involved.
- Minimum XWiki version: **17.10.14**; tested on **17.10.14** and **18.4.2**.
- Public source repository:
  <https://github.com/seibert-media/xwiki-linchpin-launchpad>.

## License

GNU Lesser General Public License 2.1, see [LICENSE](LICENSE).

## Status

Version 0.3.0, 2026-10-26, every app is a page, application space `Launchpad`
with `Launchpad.Code`. Built: Create dialog entry,
sheet with form and URL validation, Live Data list, page and space rights,
attachment icons, tags, likes, configurable "new" window, favourites without
reload, mandatory and recommended apps (global and per department), header
link, Applications-panel entry, "My apps" panel, profile tab with preferences,
suggestions with publish/reject inbox, bulk edit, nightly link check with a
marker on the tile, admin section, translation bundle (en, de), bookmark
export, required rights on every script page, Extension Manager packaging.

Not built: notifications for new suggestions (an untyped event descriptor
breaks the profile's notification settings on 17.10.14), mail, drag-and-drop
ordering, translations of record titles, pagination.
