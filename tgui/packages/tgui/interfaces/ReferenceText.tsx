import { useBackend } from '../backend';
import { Window } from '../layouts';
import { sanitizeHTML } from '../sanitize';
import { ParchmentPage } from './common/parchment';

type Data = { html: string | null };

export const ReferenceText = () => {
  const { html } = useBackend<Data>().data;

  return (
    <Window width={540} height={560}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '10px' }}>
          <div
            className="Parchment__Sheet Parchment__Sheet--list"
            style={{ flex: 1, minHeight: 0 }}
          >
            <div
              className="Parchment__Scroll"
              style={{ padding: '10px 14px', overflowWrap: 'anywhere' }}
            >
              {html ? (
                <div
                  // biome-ignore lint/security/noDangerouslySetInnerHtml: sanitized
                  dangerouslySetInnerHTML={{ __html: sanitizeHTML(html) }}
                />
              ) : (
                'There is nothing here.'
              )}
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};
