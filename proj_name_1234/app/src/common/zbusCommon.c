
#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/zbus/zbus.h>

#include "zbusCommon.h"

/**** Template Channel ***********************************************************************************************/

#if CONFIG_APP_TEMPLATE_DRIVER

ZBUS_CHAN_DEFINE( ZBUS_CHAN_TEMPLATE_VAL_SET, /* Name */
                  ZbusMsgTemplate,            /* Message type */
                  NULL,                       /* Validator */
                  NULL,                       /* User data */
                  ZBUS_OBSERVERS_EMPTY,       /* observers */
                  ZBUS_MSG_INIT( 0 )          /* Initial value major 0, minor 1, build 2 */
);

ZBUS_CHAN_DEFINE( ZBUS_CHAN_TEMPLATE_VAL_SUB, /* Name */
                  ZbusMsgTemplate,            /* Message type */
                  NULL,                       /* Validator */
                  NULL,                       /* User data */
                  ZBUS_OBSERVERS_EMPTY,       /* observers */
                  ZBUS_MSG_INIT( 0 )          /* Initial value major 0, minor 1, build 2 */
);

ZBUS_CHAN_DEFINE( ZBUS_CHAN_TEMPLATE_VAL_PUB_REQ, /* Name */
                  ZbusMsgTemplate,                /* Message type */
                  NULL,                           /* Validator */
                  NULL,                           /* User data */
                  ZBUS_OBSERVERS_EMPTY,           /* observers */
                  ZBUS_MSG_INIT( 0 )              /* Initial value major 0, minor 1, build 2 */
);
#endif // CONFIG_APP_TEMPLATE_DRIVER
