import React from 'react';
import { BrowserRouter as Router } from 'react-router-dom';
import { ThemeProvider } from './context/theme';
import { SessionProvider } from './context/session';
import { ScaleProvider } from './context/scale';
import { ModalProvider } from './context/modal';
import SvgAssets from './components/ui/SvgAssets';
import Routing from './routes/routing';

function App() {
  return (
    <ThemeProvider>
      <Router>
        <ScaleProvider>
          <SessionProvider>
            <ModalProvider>
              <SvgAssets />
              <Routing />
            </ModalProvider>
          </SessionProvider>
        </ScaleProvider>
      </Router>
    </ThemeProvider>
  );
}

export default App;
