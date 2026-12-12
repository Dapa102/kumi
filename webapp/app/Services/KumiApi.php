<?php

namespace App\Services;

use App\Exceptions\KumiApiException;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;

class KumiApi
{
    private ?string $token = null;

    public function __construct(
        private readonly string $baseUrl,
        private readonly int $timeout = 10,
        private readonly int $tzOffsetMinutes = 420,
    ) {}

    public function withToken(?string $token): static
    {
        $clone = clone $this;
        $clone->token = $token;

        return $clone;
    }

    /**
     * @return array<string, mixed>
     */
    public function login(string $email, string $password): array
    {
        return $this->request('POST', '/api/v1/auth/login', [
            'email' => $email,
            'password' => $password,
        ], authenticated: false);
    }

    /**
     * @return array<string, mixed>
     */
    public function get(string $path, array $query = []): array
    {
        return $this->request('GET', $path, $query);
    }

    /**
     * @return array<string, mixed>
     */
    public function post(string $path, array $payload = []): array
    {
        return $this->request('POST', $path, $payload);
    }

    /**
     * @return array<string, mixed>
     */
    public function put(string $path, array $payload = []): array
    {
        return $this->request('PUT', $path, $payload);
    }

    /**
     * @return array<string, mixed>
     */
    public function patch(string $path, array $payload = []): array
    {
        return $this->request('PATCH', $path, $payload);
    }

    /**
     * @return array<string, mixed>
     */
    public function delete(string $path): array
    {
        return $this->request('DELETE', $path);
    }

    /**
     * @param  array<string, mixed>  $payload
     * @return array<string, mixed>
     */
    private function request(
        string $method,
        string $path,
        array $payload = [],
        bool $authenticated = true,
    ): array {
        $headers = [
            'Accept' => 'application/json',
            'X-Timezone-Offset' => (string) $this->tzOffsetMinutes,
        ];
        if ($authenticated && $this->token) {
            $headers['Authorization'] = 'Bearer '.$this->token;
        }

        try {
            $response = Http::baseUrl($this->baseUrl)
                ->timeout($this->timeout)
                ->withHeaders($headers)
                ->send($method, $path, match ($method) {
                    'GET' => ['query' => $payload],
                    default => ['json' => $payload],
                });
        } catch (ConnectionException $exception) {
            throw new KumiApiException(
                'Tidak dapat terhubung ke API Kumi. Periksa koneksi server.',
                503,
                'API_UNAVAILABLE',
            );
        }

        return $this->decode($response);
    }

    /**
     * @return array<string, mixed>
     */
    private function decode(Response $response): array
    {
        if ($response->successful()) {
            $json = $response->json();

            return is_array($json) ? $json : [];
        }

        $body = $response->json();
        $detail = is_array($body) && isset($body['detail']) ? $body['detail'] : null;
        if (is_array($detail)) {
            $message = (string) ($detail['message'] ?? 'Permintaan ke API gagal.');
            $code = (string) ($detail['code'] ?? 'API_ERROR');
            $fields = is_array($detail['fields'] ?? null) ? $detail['fields'] : [];
        } else {
            $message = is_string($detail) && $detail !== ''
                ? $detail
                : 'Permintaan ke API gagal.';
            $code = 'API_ERROR';
            $fields = [];
        }

        throw new KumiApiException($message, $response->status(), $code, $fields);
    }
}
