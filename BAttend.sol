// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract BAttend {
    struct DataKehadiran {
        address walletAddress;
        string fullName;
        string nim;
        string matkul;
        uint256 pertemuan;
        uint256 timestamp;
    }

    // Semua riwayat presensi (dipakai getSemuaRiwayat & riwayatKehadiran)
    DataKehadiran[] public riwayatKehadiran;

    // Status hadir per wallet, per matkul, per pertemuan
    // statusKehadiran[wallet][matkul][pertemuan] = true/false
    mapping(address => mapping(string => mapping(uint256 => bool))) private statusKehadiran;

    address public admin;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Bukan admin!");
        _;
    }

    function submitKehadiran(
        string memory fullName,
        string memory nim,
        string memory matkul,
        uint256 pertemuan
    ) public {
        require(!statusKehadiran[msg.sender][matkul][pertemuan], "Sudah absen di pertemuan ini!");

        riwayatKehadiran.push(
            DataKehadiran(msg.sender, fullName, nim, matkul, pertemuan, block.timestamp)
        );
        statusKehadiran[msg.sender][matkul][pertemuan] = true;
    }

    function cekStatusHadir(
        address wallet,
        string memory matkul,
        uint256 pertemuan
    ) public view returns (bool) {
        return statusKehadiran[wallet][matkul][pertemuan];
    }

    function getSemuaRiwayat() public view returns (DataKehadiran[] memory) {
        return riwayatKehadiran;
    }

    // Reset absensi untuk satu wallet di satu matkul & pertemuan tertentu (admin only)
    function resetAbsensi(
        address targetWallet,
        string memory matkul,
        uint256 pertemuan
    ) public onlyAdmin {
        require(statusKehadiran[targetWallet][matkul][pertemuan], "Wallet ini belum absen di sesi ini!");

        statusKehadiran[targetWallet][matkul][pertemuan] = false;

        // Hapus entri yang cocok dari array riwayat (dan rapikan array biar ga bolong)
        for (uint256 i = 0; i < riwayatKehadiran.length; i++) {
            if (
                riwayatKehadiran[i].walletAddress == targetWallet &&
                keccak256(bytes(riwayatKehadiran[i].matkul)) == keccak256(bytes(matkul)) &&
                riwayatKehadiran[i].pertemuan == pertemuan
            ) {
                riwayatKehadiran[i] = riwayatKehadiran[riwayatKehadiran.length - 1];
                riwayatKehadiran.pop();
                break;
            }
        }
    }
}
