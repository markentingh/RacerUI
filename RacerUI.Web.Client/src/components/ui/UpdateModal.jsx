import React from 'react';
import { useModal } from '@/context/modal';

// "Checking for new version..." - shown by ModalProvider while
// /api/update/check is in flight; stays up when an update installs because
// the app exits as soon as setup.exe takes over.
export default function UpdateModal() {
  const { updateModalOpen, updateModalLabel } = useModal();
  if (!updateModalOpen) return null;

  return (
    <div className="quit-modal-backdrop">
      <div className="quit-modal">
        <div className="update-modal-spinner" />
        <div className="quit-modal-message">{updateModalLabel}</div>
      </div>
    </div>
  );
}
