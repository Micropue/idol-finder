package com.idolfinder;

import com.idolfinder.actor.JdbcActorRepository;
import com.idolfinder.admin.JdbcAdminAuth;
import com.idolfinder.admin.JdbcAdminCatalog;
import com.idolfinder.config.AppConfig;
import com.idolfinder.db.Database;
import com.idolfinder.home.JdbcHomeRepository;
import com.idolfinder.movie.JdbcMovieRepository;
import com.idolfinder.search.JdbcSearchRepository;
import com.idolfinder.web.AppServer;
import io.javalin.Javalin;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public final class Application {
    private static final Logger LOGGER = LoggerFactory.getLogger(Application.class);

    private Application() {
    }

    public static void main(String[] args) {
        AppConfig config = AppConfig.fromEnvironment();
        Database database = Database.connect(config);
        Javalin app = AppServer.create(
                config,
                database::isHealthy,
                new JdbcMovieRepository(database.dataSource()),
                new JdbcHomeRepository(database.dataSource()),
                new JdbcActorRepository(database.dataSource()),
                new JdbcSearchRepository(database.dataSource()),
                new JdbcAdminAuth(database.dataSource()),
                new JdbcAdminCatalog(database.dataSource()),
                database::close
        );

        try {
            app.start(config.port());
        } catch (RuntimeException exception) {
            database.close();
            throw exception;
        }

        Runtime.getRuntime().addShutdownHook(new Thread(app::stop, "idol-finder-shutdown"));
        LOGGER.info("Idol Finder API is ready at http://localhost:{}", config.port());
    }
}

