from collections.abc import Callable, Coroutine
from typing import Any

from fastapi import Request, Response
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.routing import APIRoute


class PrivateRequestRoute(APIRoute):
    def get_route_handler(self) -> Callable[[Request], Coroutine[Any, Any, Response]]:
        handle = super().get_route_handler()

        async def handle_private_request(request: Request) -> Response:
            try:
                return await handle(request)
            except RequestValidationError:
                # FastAPI normally echoes invalid input, including coordinates.
                return JSONResponse(
                    status_code=422,
                    content={"detail": "Invalid request.", "code": "invalid_request"},
                )

        return handle_private_request
