import React, { createContext, useContext, useState, useCallback, useEffect } from 'react';
import QuitModal from '@/components/ui/QuitModal';
import UpdateModal from '@/components/ui/UpdateModal';

const ModalContext = createContext(null);

// App-level modal provider - renders global modals on top of the app so any
// component (nav, login page, pages) can open them via useModal().
export function ModalProvider({ children }) {
  const [quitModalOpen, setQuitModalOpen] = useState(false);
  const [updateModalOpen, setUpdateModalOpen] = useState(false);
  const [updateModalLabel, setUpdateModalLabel] = useState('Checking for new version...');

  const openQuitModal = useCallback(() => setQuitModalOpen(true), []);
  const closeQuitModal = useCallback(() => setQuitModalOpen(false), []);

  // On app start: the server checks GitHub for a newer release; when one was
  // downloaded it also starts setup.exe, which waits for the app to exit.
  // /api/quit closes the server (and with it the Tauri shell); setup then
  // copies the files and restarts RacerUI.exe.
  useEffect(() => {
    setUpdateModalOpen(true);
    fetch('/api/update/check')
      .then((r) => (r.ok ? r.json() : null))
      .then((data) => {
        if (data?.updateAvailable) {
          setUpdateModalLabel('Updating RacerUI...');
          fetch('/api/quit', { method: 'POST' }).catch(() => {});
        } else {
          setUpdateModalOpen(false);
        }
      })
      .catch(() => setUpdateModalOpen(false));
  }, []);

  return (
    <ModalContext.Provider value={{
      quitModalOpen, openQuitModal, closeQuitModal,
      updateModalOpen, updateModalLabel,
    }}>
      {children}
      <QuitModal />
      <UpdateModal />
    </ModalContext.Provider>
  );
}

export function useModal() {
  const context = useContext(ModalContext);
  if (!context) throw new Error('useModal must be used within a ModalProvider');
  return context;
}
