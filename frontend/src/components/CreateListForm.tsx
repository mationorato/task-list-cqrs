import { useState, type FormEvent } from 'react';

interface CreateListFormProps {
  onSubmit: (name: string) => Promise<{ id: string }>;
  onCreated?: (id: string) => void;
}

export function CreateListForm({ onSubmit, onCreated }: CreateListFormProps) {
  const [name, setName] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!name.trim() || submitting) return;

    setSubmitting(true);
    try {
      const result = await onSubmit(name.trim());
      setName('');
      onCreated?.(result.id);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="flex gap-2 p-3">
      <input
        type="text"
        value={name}
        onChange={(e) => setName(e.target.value)}
        placeholder="New list name..."
        disabled={submitting}
        className="flex-1 px-3 py-2 text-sm border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent disabled:bg-gray-100"
      />
      <button
        type="submit"
        disabled={!name.trim() || submitting}
        className="px-3 py-2 text-sm bg-blue-500 text-white rounded-lg hover:bg-blue-600 disabled:bg-gray-300 disabled:cursor-not-allowed transition-colors"
      >
        +
      </button>
    </form>
  );
}
