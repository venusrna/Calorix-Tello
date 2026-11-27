import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { API_URL } from '@calorix/shared';
import '@calorix/shared/dist/styles/index.css';
import '@calorix/shared/dist/styles/App.css';
import App from './App';

ReactDOM.createRoot(document.getElementById('root')).render(
  <BrowserRouter basename="/consultorio">
    <App />
  </BrowserRouter>
);
