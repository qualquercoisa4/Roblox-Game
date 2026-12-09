# Original shop UI template

Source: https://github.com/EvannT-acc/roblox-ui-kits/blob/main/kits/steal-egg-kit.rbxm
Original Git blob: 85d7944f88f93dd092301352287b7cf15bf6f6b8
License: The Unlicense (public domain), subject to the upstream third-party asset terms; see https://github.com/EvannT-acc/roblox-ui-kits#third-party-assets.

The original model is vendored as inert base64 bytes. The build extracts a strictly allowlisted set of UI objects, including the original TrailShop panel, headers, color-specific trail cards, Robux gear card and buy buttons. No upstream scripts or economy logic are loaded. The existing LavaShop purchase and persistence logic is unchanged. The published build uses the extracted UI via ReplicatedStorage.ShopTemplates. If building manually, execute the import step in .github/workflows/publish.yml before Rojo.

Creator Store alternative: https://create.roblox.com/store/asset/108820470763107/Shop-Gui-Template-2024-Without-Scripts. Direct asset delivery requires authentication/permission; this asset is not included. Verify visual assets and test the published shop on mobile and desktop.
