/**
 * @file main.c
 * @date 20250526
 * @author flynnty
 * @copyright flynnty 2025
 *
 * @brief
 * Project Main
 *
 */

/**** Includes ********************************************************************************************************/
#include "app_version.h"
#include "error.h"
#include <stdint.h>
#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/task_wdt/task_wdt.h>
#include <zephyr/zbus/zbus.h>

/**** Defines *********************************************************************************************************/
/**** Types ***********************************************************************************************************/
/**** Variables *******************************************************************************************************/
/**** Macros **********************************************************************************************************/

LOG_MODULE_REGISTER( app, CONFIG_APP_LOG_LEVEL );

/**** Prototypes ******************************************************************************************************/
/**** Definitions *****************************************************************************************************/

int main( void )
{
    int ret = ERR_OK;
    LOG_DBG( "App version: %s-%s", APP_VERSION_STRING, STRINGIFY( APP_BUILD_VERSION ) );

    return ret;
}