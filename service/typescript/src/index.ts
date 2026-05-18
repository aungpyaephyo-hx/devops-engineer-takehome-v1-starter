import { createApp } from "./app";

const port = Number(process.env.PORT ?? 8080);
const app = createApp();

app.listen(port, () => {
  // TODO (candidate): replace with structured JSON log
  console.log(JSON.stringify({ event: "server.start", port }));
});
