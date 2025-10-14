module nftcreation::nftcreation_test {
    use sui::test_scenario::{Self, Scenario};
    use sui::object::{Self, UID};
    use sui::tx_context::TxContext;
    use std::string::{Self, String};
    use sui::vec_map::{Self, VecMap};
    use nftcreation::nftcreation::{Self, NFT, Registry, AdminCap, NFTTemplate};

    // Hàm test chính
    #[test]
    fun test_nftcreation_flow() {
        // Bắt đầu kịch bản test
        let mut scenario = test_scenario::begin(@0x1);
        let ctx = test_scenario::ctx(&mut scenario);

        // Bước 1: Khởi tạo module
        nftcreation::init(NFTCREATION {}, ctx);
        test_scenario::next_tx(&mut scenario, @0x1);

        // Bước 2: Lấy AdminCap và Registry
        let admin_cap = test_scenario::take_from_sender<AdminCap>(&scenario);
        let mut registry = test_scenario::take_shared<Registry>(&scenario);

        // Bước 3: Thêm một mẫu NFT vào Registry
        let attributes = vec_map::empty<String, String>();
        vec_map::insert(&mut attributes, string::utf8(b"Rarity"), string::utf8(b"Legendary"));
        nftcreation::add_nft_template(
            &admin_cap,
            &mut registry,
            b"Legendary Sword",
            b"A powerful sword forged in ancient times",
            b"ipfs://sword_image.jpg",
            attributes,
            test_scenario::ctx(&mut scenario)
        );
        test_scenario::next_tx(&mut scenario, @0x1);

        // Bước 4: Mint NFT từ mẫu (index = 0)
        let user = @0x2;
        test_scenario::next_tx(&mut scenario, user);
        nftcreation::mint_nft(&registry, 0, test_scenario::ctx(&mut scenario));
        test_scenario::next_tx(&mut scenario, user);

        // Bước 5: Kiểm tra NFT đã được mint và chuyển cho user
        let nft = test_scenario::take_from_sender<NFT>(&scenario);
        assert!(nftcreation::get_name(&nft) == &string::utf8(b"Legendary Sword"), 0);
        assert!(nftcreation::get_description(&nft) == &string::utf8(b"A powerful sword forged in ancient times"), 1);
        assert!(nftcreation::get_image_url(&nft) == &string::utf8(b"ipfs://sword_image.jpg"), 2);
        let attributes = nftcreation::get_attributes(&nft);
        assert!(vec_map::get(attributes, &string::utf8(b"Rarity")) == &string::utf8(b"Legendary"), 3);

        // Trả lại các object để kết thúc test
        test_scenario::return_to_sender(&scenario, nft);
        test_scenario::return_to_sender(&scenario, admin_cap);
        test_scenario::return_shared(registry);
        test_scenario::end(scenario);
    }

    // Test lỗi khi mint với index không hợp lệ
    #[test]
    #[expected_failure(abort_code = sui::vec_map::EIndexOutOfBounds)]
    fun test_mint_invalid_index() {
        let mut scenario = test_scenario::begin(@0x1);
        let ctx = test_scenario::ctx(&mut scenario);

        // Khởi tạo module
        nftcreation::init(NFTCREATION {}, ctx);
        test_scenario::next_tx(&mut scenario, @0x1);

        // Lấy Registry
        let registry = test_scenario::take_shared<Registry>(&scenario);

        // Thử mint với index không tồn tại
        let user = @0x2;
        test_scenario::next_tx(&mut scenario, user);
        nftcreation::mint_nft(&registry, 0, test_scenario::ctx(&mut scenario));

        // Trả lại Registry
        test_scenario::return_shared(registry);
        test_scenario::end(scenario);
    }
}