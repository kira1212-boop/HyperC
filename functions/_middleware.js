export async function onRequest(context) {
  const ua = (context.request.headers.get("User-Agent") || "").toLowerCase();
  const url = new URL(context.request.url);
  if (url.pathname === "/" && (ua.includes("curl") || ua.includes("wget"))) {
    url.pathname = "/install.sh";
    return context.env.ASSETS.fetch(url);
  }
  return context.next();
}
