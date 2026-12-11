#include "EUI.h"
#include "EUIPlugin.h"

EUIPlugin::EUIPlugin()
{
#ifdef EUI_BUILD_STATIC_LIB
    Q_INIT_RESOURCE(eui);
    Q_INIT_RESOURCE(Charts);
    Q_INIT_RESOURCE(EUIStaticModule);
#endif
}

void EUIPlugin::registerTypes(const char *uri)
{
    EUI::getInstance()->registerTypes(uri);
}

void EUIPlugin::initializeEngine(QQmlEngine *engine, const char *uri)
{
    EUI::getInstance()->initializeEngine(engine, uri);
}
