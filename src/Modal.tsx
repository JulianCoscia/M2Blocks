import React, { useEffect } from 'react';
import './index.css';

interface ModalProps {
  message: string;
  onClose: () => void;
}

export const Modal: React.FC<ModalProps> = ({ message, onClose }) => {
  useEffect(() => {
    const timer = setTimeout(() => onClose(), 4000);
    return () => clearTimeout(timer);
  }, [onClose]);

  return (
    <div className="modal-backdrop">
      <div className="modal-content">
        <h2>{message}</h2>
      </div>
    </div>
  );
};