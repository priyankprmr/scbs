//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <printing/printing_plugin.h>
#include <whatsapp_share_plus/whatsapp_share_plus_plugin_c_api.h>

void RegisterPlugins(flutter::PluginRegistry* registry) {
  PrintingPluginRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("PrintingPlugin"));
  WhatsappSharePlusPluginCApiRegisterWithRegistrar(
      registry->GetRegistrarForPlugin("WhatsappSharePlusPluginCApi"));
}
