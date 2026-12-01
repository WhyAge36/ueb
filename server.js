
import fs from "node:fs/promises";
import path from "node:path";
import http from "node:http";

const port = Number(process.env.PORT || 8080);
const dir = import.meta.dirname;
const indexPath = path.join(dir, "index.html");
const data_file = process.env.DATA_FILE ?? path.join(dir, "status.json");

const server = http.createServer(async (req, res) => {
    if (req.url === "/") {
      const html = await fs.readFile(indexPath);
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
      res.end(html);
    } else if (req.method === "GET" && req.url === "/api/state") {
        const json = await fs.readFile(data_file);
        res.writeHead(200, { "Content-Type": "data/json; charset=utf-8", "Cache-Control": "no-store" });
        res.end(json);
    } else if (req.method === "PUT" && req.url == "/api/state") { 
       let body = "";
        for await (const chunk of req) {
          body += chunk;
        } 
       try {
          JSON.parse(body);
        } catch {
          res.writeHead(400, { "Content-Type": "text/plain" });
          res.end("invalid json");
          return;
        }

        try {
          const tmp = data_file + ".tmp";
          await fs.writeFile(tmp, body);
          await fs.rename(tmp, data_file);
          res.writeHead(200, { "Content-Type": "text/plain" });
          res.end("ok");
        } catch (err) {
          console.error(err);
          res.writeHead(500, { "Content-Type": "text/plain" });
          res.end("save failed");
        }
} else {
        res.writeHead(404, { "Content-Type": "text/plain" });
        res.end("not found");
    }
});

server.listen(port, () => {
 console.log(`Listening on http://localhost:${port})`);
});
