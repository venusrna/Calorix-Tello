import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { AuthGate, RoleGate } from '@calorix/shared';
import '@calorix/shared/dist/styles/index.css';
import '@calorix/shared/dist/styles/App.css';
import './styles.css';
import App from './App';

ReactDOM.createRoot(document.getElementById('root')).render(
  <BrowserRouter basename="/paciente">
    <AuthGate permitirSetup={false}>
      <RoleGate roles={['paciente']}>
        <App />
      </RoleGate>
    </AuthGate>
  </BrowserRouter>
);
