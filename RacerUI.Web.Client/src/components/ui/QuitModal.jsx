import React from 'react';
import { useModal } from '@/context/modal';

// "Do you really want to quit RacerUI?" - rendered once at the app level by
// ModalProvider. Yes POSTs /api/quit; the server exits and the Tauri shell
// closes the window when the sidecar dies.
export default function QuitModal() {
  const { quitModalOpen, closeQuitModal } = useModal();
  if (!quitModalOpen) return null;

  const quit = () => {
    fetch('/api/quit', { method: 'POST' }).catch(() => {});
    closeQuitModal();
  };

  return (
    <div
      className="quit-modal-backdrop"
      onClick={(e) => { if (e.target === e.currentTarget) closeQuitModal(); }}
    >
      <div className="quit-modal">
        <div className="quit-modal-message">Do you really want to quit RacerUI?</div>
        <div className="quit-modal-actions">
          <button className="quit-cancel-btn" onClick={closeQuitModal}>Cancel</button>
          <button className="quit-confirm-btn" onClick={quit}>Yes</button>
        </div>
      </div>
    </div>
  );
}
