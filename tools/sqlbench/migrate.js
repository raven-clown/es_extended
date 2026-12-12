const fs = require("fs");
const path = require("path");
const mysql = require("mysql2/promise");
const { nowMs, SERVER } = require("./lib");

function split(sql) {
    const statements = [];
    let current = [];

    for (const line of sql.split(/\r?\n/)) {
        if (/\S/.test(line) && !/^\s*--/.test(line)) {
            current.push(line);

            if (/;\s*$/.test(line)) {
                statements.push(current.join("\n").replace(/;\s*$/, ""));
                current = [];
            }
        }
    }

    if (current.length > 0) {
        statements.push(current.join("\n"));
    }

    return statements;
}

async function main() {
    const [database, mode, ...sources] = process.argv.slice(2);
    const root = await mysql.createConnection({ ...SERVER, multipleStatements: true });

    if (mode === "create") {
        await root.query(`DROP DATABASE IF EXISTS \`${database}\`; CREATE DATABASE \`${database}\``);
    }

    await root.query(`USE \`${database}\``);

    for (const source of sources) {
        const files = fs.statSync(source).isDirectory() ? fs.readdirSync(source).filter((f) => f.endsWith(".sql")).sort().map((f) => path.join(source, f)) : [source];

        for (const file of files) {
            const started = nowMs();
            let skipped = 0;

            for (const statement of split(fs.readFileSync(file, "utf8"))) {
                try {
                    await root.query(statement);
                } catch (error) {
                    if (/Duplicate column name|Duplicate key name/.test(error.message)) {
                        skipped++;
                    } else {
                        console.log(`  FAILED ${path.basename(file)}: ${error.message}`);
                    }
                }
            }

            console.log(`  ${path.basename(file)}: ${Math.round(nowMs() - started)} ms${skipped ? `, ${skipped} already there` : ""}`);
        }
    }

    await root.end();
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
