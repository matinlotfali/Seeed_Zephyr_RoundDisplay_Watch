#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/zbus/zbus.h>

#include "zbusCommon.h"

/**** Template Channel ************************************************************************************************/

#ifdef CONFIG_APP_TEMPLATE_DRIVER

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

/**** Button Channel **************************************************************************************************/

#ifdef CONFIG_APP_BUTTON_DRIVER

ZBUS_CHAN_DEFINE( ZBUS_CHAN_BUTTON_SUB, /* Name */
                  ZbusMsgButton,        /* Message type */
                  NULL,                 /* Validator */
                  NULL,                 /* User data */
                  ZBUS_OBSERVERS_EMPTY, /* observers */
                  ZBUS_MSG_INIT( 0 )    /* Initial value major 0, minor 1, build 2 */
);

#endif // CONFIG_APP_BUTTON_DRIVER

/**** LED Channel *****************************************************************************************************/

#ifdef CONFIG_APP_LED_DRIVER

ZBUS_CHAN_DEFINE( ZBUS_CHAN_LED_STATE_SET, /* Name */
                  ZbusMsgLed,              /* Message type */
                  NULL,                    /* Validator */
                  NULL,                    /* User data */
                  ZBUS_OBSERVERS_EMPTY,    /* observers */
                  ZBUS_MSG_INIT( 0 )       /* Initial value major 0, minor 1, build 2 */
);

ZBUS_CHAN_DEFINE( ZBUS_CHAN_LED_STATE_RESP, /* Name */
                  ZbusMsgLed,               /* Message type */
                  NULL,                     /* Validator */
                  NULL,                     /* User data */
                  ZBUS_OBSERVERS(),         /* observers */
                  ZBUS_MSG_INIT( 0 )        /* Initial value major 0, minor 1, build 2 */
);

ZBUS_CHAN_DEFINE( ZBUS_CHAN_LED_STATE_REQ, /* Name */
                  ZbusMsgLed,              /* Message type */
                  NULL,                    /* Validator */
                  NULL,                    /* User data */
                  ZBUS_OBSERVERS(),        /* observers */
                  ZBUS_MSG_INIT( 0 )       /* Initial value major 0, minor 1, build 2 */
);

#endif // CONFIG_APP_LED_DRIVER

/**********************************************************************************************************************/