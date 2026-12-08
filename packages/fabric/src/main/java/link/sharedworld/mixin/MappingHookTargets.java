package link.sharedworld.mixin;

import link.sharedworld.util.ClassProbe;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/** Bytecode-only optional hooks: safe during loader transformation. */
final class MappingHookTargets {
    private static final Logger LOGGER = LoggerFactory.getLogger(MappingHookTargets.class);
    private static final String PREFIX = "link.sharedworld.mixin.";
    static final String XAERO_PLUS = "xaeroplus.util.DataFolderResolveUtil";
    static final String VOXEL = "com.mamiyaotaru.voxelmap.WaypointManager";
    static final String BOBBY = "de.johni0702.minecraft.bobby.FakeChunkManager";
    static final String VOXY = "me.cortex.voxy.client.VoxyClientInstance";

    private MappingHookTargets() {}

    static boolean isMappingMixin(String mixin) {
        return switch (mixin) {
            case PREFIX + "XaeroPlusDataFolderMixin", PREFIX + "VoxelMapHostNameMixin",
                 PREFIX + "VoxelMapServerIdentityMixin", PREFIX + "BobbyWorldNameMixin",
                 PREFIX + "VoxyStoragePathMixin" -> true;
            default -> false;
        };
    }

    static boolean present(String mixin, String target) {
        String method = switch (mixin) {
            case PREFIX + "XaeroPlusDataFolderMixin" -> "resolveDataFolder";
            case PREFIX + "VoxelMapHostNameMixin" -> "getMapName";
            case PREFIX + "VoxelMapServerIdentityMixin" -> "resolveServerWorldName";
            case PREFIX + "BobbyWorldNameMixin" -> "getCurrentWorldOrServerName";
            case PREFIX + "VoxyStoragePathMixin" -> "getBasePath";
            default -> null;
        };
        String descriptor = switch (mixin) {
            case PREFIX + "VoxelMapHostNameMixin", PREFIX + "VoxelMapServerIdentityMixin" -> "()Ljava/lang/String;";
            case PREFIX + "VoxyStoragePathMixin" -> "()Ljava/nio/file/Path;";
            default -> null; // Minecraft argument descriptors vary by mapping namespace
        };
        boolean found = method != null && ClassProbe.definesMethod(target, MappingHookTargets.class.getClassLoader(), method, descriptor);
        LOGGER.info("SharedWorld optional mapping hook {}#{} present={}", target, method, found);
        return found;
    }
}
