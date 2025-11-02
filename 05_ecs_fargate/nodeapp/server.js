import express from 'express';

const app = express();

app.get('/', (req, res) => {
  console.log('Request came');
  res.status(200).send('Hello from ECS');
});

const port = process.env.PORT || 8000;
app.listen(port, () => {
  console.log(`Server is listening on port ${port}...`);
});
