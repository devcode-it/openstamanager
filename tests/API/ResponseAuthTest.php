<?php

/*
 * OpenSTAManager: il software gestionale open source per l'assistenza tecnica e la fatturazione
 * Copyright (C) DevCode s.r.l.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

declare(strict_types=1);

namespace Tests\API;

use API\Response;
use PHPUnit\Framework\TestCase;

class ResponseAuthTest extends TestCase
{
    private $authorization_backup;

    protected function setUp(): void
    {
        $this->authorization_backup = $_SERVER['HTTP_AUTHORIZATION'] ?? null;
        unset($_SERVER['HTTP_AUTHORIZATION']);
    }

    protected function tearDown(): void
    {
        if ($this->authorization_backup !== null) {
            $_SERVER['HTTP_AUTHORIZATION'] = $this->authorization_backup;
        } else {
            unset($_SERVER['HTTP_AUTHORIZATION']);
        }
    }

    public function testGetBearerTokenWithValidHeader()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Bearer abc123def456';

        $this->assertSame('abc123def456', Response::getBearerToken());
    }

    public function testGetBearerTokenIsCaseInsensitiveOnScheme()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'bearer abc123def456';
        $this->assertSame('abc123def456', Response::getBearerToken());

        $_SERVER['HTTP_AUTHORIZATION'] = 'BEARER abc123def456';
        $this->assertSame('abc123def456', Response::getBearerToken());
    }

    public function testGetBearerTokenTrimsTokenValue()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Bearer   abc123def456   ';

        $this->assertSame('abc123def456', Response::getBearerToken());
    }

    public function testGetBearerTokenWithMultipleSpacesAfterScheme()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Bearer    abc123def456';

        $this->assertSame('abc123def456', Response::getBearerToken());
    }

    public function testGetBearerTokenReturnsNullWhenHeaderMissing()
    {
        $this->assertNull(Response::getBearerToken());
    }

    public function testGetBearerTokenReturnsNullWithWrongScheme()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Basic dXNlcjpwYXNz';

        $this->assertNull(Response::getBearerToken());
    }

    public function testGetBearerTokenReturnsNullWithEmptyToken()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Bearer ';

        $this->assertNull(Response::getBearerToken());
    }

    public function testGetBearerTokenReturnsNullWithSchemeOnlyAndSpaces()
    {
        $_SERVER['HTTP_AUTHORIZATION'] = 'Bearer    ';

        $this->assertNull(Response::getBearerToken());
    }

    public function testMaskTokenWithLongToken()
    {
        $token = 'abcdefghij1234567890';

        $this->assertSame('abc***890', Response::maskToken($token));
    }

    public function testMaskTokenWithShortToken()
    {
        $this->assertSame('***', Response::maskToken('short'));
    }

    public function testMaskTokenWithExactlyEightCharacters()
    {
        $this->assertSame('***', Response::maskToken('12345678'));
    }

    public function testMaskTokenWithNineCharacters()
    {
        $this->assertSame('123***789', Response::maskToken('123456789'));
    }

    public function testMaskTokenWithNull()
    {
        $this->assertSame('', Response::maskToken(null));
    }

    public function testMaskTokenWithEmptyString()
    {
        $this->assertSame('', Response::maskToken(''));
    }
}
