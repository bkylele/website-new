const session = pl.create();
const report = err => console.error(session.format_answer(err));

// "#/projects/solver" becomes show_page([projects,solver]).
function show() {
  const path = location.hash.split("/").slice(1)
    .filter(s => /^[a-z][a-z0-9_]*$/.test(s));
  session.query("show_page([" + path.join(",") + "]).", {
    success: () => session.answer({
      fail: () => console.error("show_page failed", path),
      error: report
    }),
    error: report
  });
}

// Console helper: ask("related(website, X).")
const ask = q => session.query(q, {
  success: () => session.answers(a => console.log(session.format_answer(a))),
  error: report
});

session.consult("site.pl", {
  success: () => { addEventListener("hashchange", show); show(); },
  error: report
});
