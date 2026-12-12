<?php

namespace App\Exceptions;

use RuntimeException;

class KumiApiException extends RuntimeException
{
    /**
     * @param  array<string, string>  $fields
     */
    public function __construct(
        string $message,
        private readonly int $status = 500,
        private readonly string $errorCode = 'INTERNAL_ERROR',
        private readonly array $fields = [],
    ) {
        parent::__construct($message);
    }

    public function getStatus(): int
    {
        return $this->status;
    }

    public function getErrorCode(): string
    {
        return $this->errorCode;
    }

    /**
     * @return array<string, string>
     */
    public function getFields(): array
    {
        return $this->fields;
    }
}
