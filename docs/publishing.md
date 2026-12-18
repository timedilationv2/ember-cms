# Publish an Ember book on GitHub

Use a dedicated demonstration book with fictional examples. The public repository is a snapshot. Editing a page in Ember leaves the snapshot unchanged until the next export.

1. Open the book in Ember. Choose **Export** and download **Markdown**. For a single procedure, open the page first and export just that page. For a visual companion, export a PDF from the same revision.
2. Review the export locally. Remove personal data, real tickets, passwords, tokens and private links. Check image content, filenames and PDF metadata. Keep the database, .env and backup archives private.
3. Put the reviewed Markdown in `docs/books/<book-slug>/README.md`. Save approved images in an adjacent `images/` folder and replace local URLs with relative links. Keep the PDF beside the README if needed.
4. Add the book title, audience, revision date and a table of contents. Link the book from the repository README. Review the diff before pushing. Everything under docs is also in the public Pages publishing path.
5. Open the published book while signed out. Check its images, chapter links and download. Record the commit in the private Ember book so the next editor can compare revisions.

## Choosing an export

| Format | Use |
| --- | --- |
| Markdown | GitHub reading, revision history and knowledge-base ingestion |
| PDF | A fixed-layout sample for portfolio readers |
| HTML | A standalone reading copy after reviewing embedded content |
| ZIP | Private transfer between instances after review |

For automation, the [API routes](../routes/api.php) expose GET /api/books/{id}/export/markdown and GET /api/pages/{id}/export/markdown. Use the numeric ID and an authorized account. Stage exports privately for review before publication.
