import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { afterEach, expect, test, vi } from 'vitest';
import Contact from '@/components/Contact';

vi.mock('canvas-confetti', () => ({ default: vi.fn() }));

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

function fillAndSubmit() {
  const fill = (label: RegExp, value: string) =>
    fireEvent.change(screen.getByLabelText(label), { target: { value } });

  fill(/Votre Nom/, 'Ferid Saad');
  fill(/Votre Email/, 'ferid@example.com');
  fill(/Votre Message/, 'Ceci est un message de test.');
  fireEvent.click(screen.getByRole('button', { name: /Envoyer le message/ }));
}

test("le formulaire envoie les données à l'API et confirme l'envoi", async () => {
  const fetchMock = vi.fn().mockResolvedValue(
    new Response(JSON.stringify({ success: true }), { status: 201 })
  );
  vi.stubGlobal('fetch', fetchMock);

  render(<Contact />);
  fillAndSubmit();

  await screen.findByText('Message envoyé avec succès !');
  const [url, options] = fetchMock.mock.calls[0];
  expect(url).toBe('/api/contact');
  expect(JSON.parse(options.body)).toMatchObject({
    name: 'Ferid Saad',
    email: 'ferid@example.com',
  });
});

test("l'erreur renvoyée par l'API est affichée à l'utilisateur", async () => {
  vi.stubGlobal('fetch', vi.fn().mockResolvedValue(
    new Response(JSON.stringify({ error: 'Données invalides' }), { status: 400 })
  ));
  const onShowToast = vi.fn();

  render(<Contact onShowToast={onShowToast} />);
  fillAndSubmit();

  await waitFor(() => expect(onShowToast).toHaveBeenCalledWith('Données invalides'));
  expect(screen.queryByText('Message envoyé avec succès !')).toBeNull();
});
