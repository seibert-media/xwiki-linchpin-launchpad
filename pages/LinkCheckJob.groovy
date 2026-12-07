def names = services.query.xwql("select distinct doc.fullName from Document doc, doc.object(Launchpad.Code.AppClass) as app where doc.fullName <> 'Launchpad.Code.AppTemplate'").execute()
for (name in names) {
  def record = xwiki.getDocument(name)
  if (!record) continue
  def app = record.getObject("Launchpad.Code.AppClass")
  if (!app) continue
  def url = app.getValue("url")
  if (!url) continue
  def status
  try {
    def connection = new URL(url).openConnection()
    connection.requestMethod = "HEAD"
    connection.connectTimeout = 5000
    connection.readTimeout = 5000
    connection.instanceFollowRedirects = true
    status = String.valueOf(connection.responseCode)
  } catch (Exception e) {
    status = e.class.simpleName
  }
  if (app.getValue("linkStatus") != status) {
    app.set("linkStatus", status)
    record.save("Link check: " + status, true)
  }
}
