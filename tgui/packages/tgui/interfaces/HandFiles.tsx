import { useState } from 'react';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { sanitizeHTML } from '../sanitize';
import {
  INK_FAINT,
  INK_SOFT,
  ParchmentPage,
  tocLinkStyle,
} from './common/parchment';

type Agent = {
  name: string;
  codename?: string | null;
  appearance?: string | null;
  profession?: string;
  notes?: string | null;
};

type Data = { agents: Agent[] };

export const HandFiles = () => {
  const { agents } = useBackend<Data>().data;
  const [selected, setSelected] = useState<string | null>(null);
  const agent = agents.find(({ name }) => name === selected) ?? agents[0];

  return (
    <Window title="Hand's Files: Agents of the Court" width={680} height={480}>
      <Window.Content>
        <ParchmentPage style={{ height: '100%', padding: '8px' }}>
          <div style={{ display: 'flex', height: '100%', gap: '8px' }}>
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ flex: '0 0 200px' }}
            >
              <div className="Parchment__Header">Current Agents</div>
              <div className="Parchment__Scroll">
                {agents.map(({ name }) => (
                  <button
                    key={name}
                    type="button"
                    className="toc-link"
                    style={{
                      ...tocLinkStyle(name === agent?.name),
                      overflowWrap: 'anywhere',
                    }}
                    onClick={() => setSelected(name)}
                  >
                    {decodeHtmlEntities(name)}
                  </button>
                ))}
              </div>
            </div>
            <div
              className="Parchment__Sheet Parchment__Sheet--list"
              style={{ flex: 1, minWidth: 0 }}
            >
              {agent && <AgentFile agent={agent} />}
            </div>
          </div>
        </ParchmentPage>
      </Window.Content>
    </Window>
  );
};

const AgentFile = (props: { agent: Agent }) => {
  const { name, codename, appearance, profession, notes } = props.agent;
  const facts = [
    ['Agent Name', name],
    ['Codename', codename],
    ['Appearance', appearance],
    ['Profession', profession],
  ];

  return (
    <>
      <div className="Parchment__Header">
        Agent File: {decodeHtmlEntities(name)}
      </div>
      <div className="Parchment__Scroll" style={{ padding: '10px 14px' }}>
        {facts.map(
          ([label, value]) =>
            !!value && (
              <div key={label} style={{ display: 'flex', gap: '8px' }}>
                <span style={{ flex: '0 0 100px', color: INK_SOFT }}>
                  {label}
                </span>
                <span style={{ flex: 1, overflowWrap: 'anywhere' }}>
                  {decodeHtmlEntities(value)}
                </span>
              </div>
            ),
        )}
        {!!notes && (
          <div
            style={{
              marginTop: '10px',
              paddingTop: '10px',
              borderTop: `1px solid ${INK_FAINT}`,
              overflowWrap: 'anywhere',
            }}
            // biome-ignore lint/security/noDangerouslySetInnerHtml: sanitized
            dangerouslySetInnerHTML={{ __html: sanitizeHTML(notes) }}
          />
        )}
      </div>
    </>
  );
};
