// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/ZKAPValidator.sol";

contract ZKAPValidatorTest is Test {
    ZKAPValidator validator;

    function setUp() public {
        validator = new ZKAPValidator();
    }

    function _dummyProofData(
        uint256 nullifier,
        uint256 commitmentRoot
    ) internal pure returns (ZKAPValidator.ZKProofData memory p) {
        p.a = [uint256(0), uint256(0)];
        p.b = [[uint256(0), uint256(0)], [uint256(0), uint256(0)]];
        p.c = [uint256(0), uint256(0)];
        p.input = [nullifier, commitmentRoot];
    }

    function test_RevertIfExpired() public {
        uint256 nullifier = 1;
        uint256 commitmentRoot = 2;

        ZKAPValidator.ZKProofData memory proof = _dummyProofData(
            nullifier,
            commitmentRoot
        );

        ZKAPValidator.ZKAPFrame memory frame = ZKAPValidator.ZKAPFrame({
            proof: proof,
            payloadCiphertext: bytes("cipher"),
            nullifier: bytes32(nullifier),
            commitmentRoot: bytes32(commitmentRoot),
            sessionHash: bytes32(0),
            expiryBlock: uint64(block.number - 1)
        });

        vm.expectRevert(ZKAPValidator.FrameExpired.selector);
        validator.submitFrame(frame);
    }
}
