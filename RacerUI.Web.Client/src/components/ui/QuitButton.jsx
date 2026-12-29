import React from 'react';
import Icon from '@/components/ui/Icon';
import { useModal } from '@/context/modal';

// X button that opens the app-level quit confirmation modal.
export default function QuitButton({ fixed = false }) {
  const { openQuitModal } = useModal();
  return (
    <div
      className={`quit-button${fixed ? ' fixed' : ''}`}
      title="Quit RacerUI"
      onClick={openQuitModal}
    >
      <Icon name="close" className="dark" />
    </div>
  );
}
