import React, { createContext, useContext, useState, useCallback } from 'react';
import QuitModal from '@/components/ui/QuitModal';

const ModalContext = createContext(null);

// App-level modal provider - renders global modals on top of the app so any
// component (nav, login page, pages) can open them via useModal().
export function ModalProvider({ children }) {
  const [quitModalOpen, setQuitModalOpen] = useState(false);

  const openQuitModal = useCallback(() => setQuitModalOpen(true), []);
  const closeQuitModal = useCallback(() => setQuitModalOpen(false), []);

  return (
    <ModalContext.Provider value={{ quitModalOpen, openQuitModal, closeQuitModal }}>
      {children}
      <QuitModal />
    </ModalContext.Provider>
  );
}

export function useModal() {
  const context = useContext(ModalContext);
  if (!context) throw new Error('useModal must be used within a ModalProvider');
  return context;
}
