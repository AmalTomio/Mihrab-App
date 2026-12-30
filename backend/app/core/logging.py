import logging

import structlog


# Prepare the way our backend writes messages to the terminal.
def configure_logging(debug: bool = False) -> None:
    # Show more detailed messages when debugging is enabled.
    log_level = logging.DEBUG if debug else logging.INFO

    # Use readable messages during development and structured
    # JSON messages when debugging is disabled.
    renderer = (
        structlog.dev.ConsoleRenderer(colors=False)
        if debug
        else structlog.processors.JSONRenderer()
    )

    # Teach our logger how to prepare each message.
    structlog.configure(
        processors=[
            structlog.contextvars.merge_contextvars,
            structlog.processors.add_log_level,
            structlog.processors.TimeStamper(
                fmt="iso",
                utc=True,
            ),
            structlog.processors.StackInfoRenderer(),
            structlog.processors.format_exc_info,
            renderer,
        ],
        wrapper_class=structlog.make_filtering_bound_logger(log_level),
        cache_logger_on_first_use=True,
    )

    # Hide routine external request messages because their URLs
    # may contain someone's private location coordinates.
    logging.getLogger("httpx").setLevel(logging.WARNING)
    logging.getLogger("httpcore").setLevel(logging.WARNING)
