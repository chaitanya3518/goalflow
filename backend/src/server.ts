import express from 'express';
import cors from 'cors';
import { PORT } from './config/env';
import routes from './routes';

const app = express();

app.use(cors());
app.use(express.json());

// API Namespace
app.use('/api', routes);

app.use((req, res) => {
  res.status(404).json({ message: 'Endpoint not found' });
});

app.listen(PORT, () => {
  console.log(`🚀 GoalFlow Backend REST API server running on http://localhost:${PORT}`);
});
