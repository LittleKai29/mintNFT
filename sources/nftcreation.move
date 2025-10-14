module nftcreation::nftcreation {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use std::string::{Self, String};
    use sui::vec_map::{Self, VecMap};
    use sui::display;
    use sui::package;

    // One-Time-Witness cho module, tên phải là NFTCREATION
    public struct NFTCREATION has drop {}

    // Struct định nghĩa NFT với metadata
    public struct NFT has key, store {
        id: UID,
        name: String,
        description: String,
        image_url: String,
        attributes: VecMap<String, String>,
    }

    // Struct lưu trữ danh sách NFT mẫu
    public struct Registry has key, store {
        id: UID,
        nfts: vector<NFTTemplate>,
    }

    // Struct cho NFT mẫu trong Registry
    public struct NFTTemplate has store {
        name: String,
        description: String,
        image_url: String,
        attributes: VecMap<String, String>,
    }

    // Struct cho quyền quản trị
    public struct AdminCap has key, store {
        id: UID,
    }

    // Khởi tạo module và thiết lập Display
    fun init(otw: NFTCREATION, ctx: &mut TxContext) {
        // Tạo AdminCap và chuyển cho người tạo module
        transfer::public_transfer(AdminCap { id: object::new(ctx) }, tx_context::sender(ctx));

        // Khởi tạo Registry rỗng
        let registry = Registry {
            id: object::new(ctx),
            nfts: vector::empty<NFTTemplate>(),
        };
        transfer::share_object(registry);

        // Thiết lập Display cho NFT
        let publisher = package::claim(otw, ctx);
        let mut display = display::new<NFT>(&publisher, ctx);
        // Định nghĩa các trường hiển thị theo chuẩn Sui Object Display
        display::add(&mut display, string::utf8(b"name"), string::utf8(b"{name}"));
        display::add(&mut display, string::utf8(b"description"), string::utf8(b"{description}"));
        display::add(&mut display, string::utf8(b"image_url"), string::utf8(b"{image_url}"));
        display::add(&mut display, string::utf8(b"project_url"), string::utf8(b"https://my-nft-project.io"));
        display::add(&mut display, string::utf8(b"creator"), string::utf8(b"My NFT Team"));
        // Commit phiên bản Display
        display::update_version(&mut display);
        transfer::public_transfer(display, tx_context::sender(ctx));
        transfer::public_transfer(publisher, tx_context::sender(ctx));
    }

    // Hàm thêm NFT mẫu vào Registry (chỉ admin)
    public fun add_nft_template(
        _cap: &AdminCap,
        registry: &mut Registry,
        name: vector<u8>,
        description: vector<u8>,
        image_url: vector<u8>,
        attributes: vector<String>,
        _ctx: &mut TxContext
    ) {
        let mut vec_map_attributes = vec_map::empty();
        let len = vector::length(&attributes);
        assert!(len % 2 == 0, 0); // Đảm bảo số phần tử là chẵn (key-value pairs)
        let mut i = 0;
        while (i < len) {
            let key = vector::borrow(&attributes, i);
            let value = vector::borrow(&attributes, i + 1);
            vec_map::insert(&mut vec_map_attributes, *key, *value);
            i = i + 2;
        };

        let template = NFTTemplate {
            name: string::utf8(name),
            description: string::utf8(description),
            image_url: string::utf8(image_url),
            attributes: vec_map_attributes,
        };
        vector::push_back(&mut registry.nfts, template);
    }

    // Hàm chọn và mint NFT từ Registry
    public fun mint_nft(
        registry: &Registry,
        index: u64,
        ctx: &mut TxContext
    ) {
        let template = vector::borrow(&registry.nfts, index);
        let nft = NFT {
            id: object::new(ctx),
            name: template.name,
            description: template.description,
            image_url: template.image_url,
            attributes: template.attributes,
        };
        // Chuyển NFT cho người gọi
        transfer::public_transfer(nft, tx_context::sender(ctx));
    }

    // Getter cho name
    public fun get_name(nft: &NFT): &String {
        &nft.name
    }

    // Getter cho description
    public fun get_description(nft: &NFT): &String {
        &nft.description
    }

    // Getter cho image_url
    public fun get_image_url(nft: &NFT): &String {
        &nft.image_url
    }

    // Getter cho attributes
    public fun get_attributes(nft: &NFT): &VecMap<String, String> {
        &nft.attributes
    }
}