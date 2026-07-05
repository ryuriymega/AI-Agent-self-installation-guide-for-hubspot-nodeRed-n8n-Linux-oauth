import {
  CrmContext,
  EmptyState,
  ExtensionPointApiActions,
  Text,
} from '@hubspot/ui-extensions';
import { hubspot } from '@hubspot/ui-extensions';

interface CrmExtensionProps {
  context: CrmContext;
  actions: ExtensionPointApiActions<'crm.record.tab'>;
}

hubspot.extend<'crm.record.tab'>(({ context, actions }: CrmExtensionProps) => (
  <CrmExtension context={context} actions={actions} />
));

const CrmExtension = ({ context: _context, actions: _actions }: CrmExtensionProps) => (
  <EmptyState title="Node-RED integration installed" layout="vertical" imageName="building">
    <Text>
      OAuth, token refresh, and webhook delivery are handled by the connected
      Node-RED service.
    </Text>
  </EmptyState>
);
