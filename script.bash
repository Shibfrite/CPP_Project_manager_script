: '
This is a script to create the base of new projects in either C or CPP
Creating the Makefile, dirs, and files for each class.
To use it write:

./script.sh language project_name classes

e.g.:
./script.bash cpp Zombie ZombieA ZombieB
this would create A Zombie project in cpp and create the .cpp and .hpp files for Zombie{A,B}
'

USE="./script.sh language project_name classes"
SRC_DIR="$2/sources"
INC_DIR="$2/includes"
CLASS_FILES=("${@:3}")
SCRIPT_DIR="$HOME/bin/PMS"

print_use(){
    echo "$1"
    echo "$USE"
}

# start script
set -e

if [[ -z "$1" ]]; then
    print_use "Missing language."
    exit 1
fi

if [[ -z "$2" ]]; then
    print_use "Missing project_name."
    exit 1
fi

if [[ -e "$2" ]]; then
	echo "Folder \"" $2 "\" already exists"
	echo "Do you wish to override this file? (Y/n)"
	read -n1 user_input
	if [[ "$user_input" == "n" ]]; then
		echo "aborted"
		exit 1
	elif [[ "$user_input" == "Y" ]]; then
		rm -r $2
	fi
fi

if [[ "$1" == "c" ]]; then
    COMPILER="gcc"
    COMPILER_FLAGS="-Wall -Wextra -Werror -g -O0"
	EXTENSION=(c h)
elif [[ "$1" == "cpp" ]]; then
    COMPILER="c++"
    COMPILER_FLAGS="-Wall -Wextra -Werror -g -O0 -std=c++98 -pedantic"
	EXTENSION=(cpp hpp)
else
    echo "invalid language."
    echo "choose: c, cpp"
    exit 1
fi

mkdir -p $SRC_DIR $INC_DIR

sed -e "s/{{PROJECT_NAME}}/$2/g" \
    -e "s/{{COMPILER}}/$COMPILER/g" \
    -e "s/{{COMPILER_FLAGS}}/$COMPILER_FLAGS/g" \
    -e "s/{{EXTENSION}}/${EXTENSION[0]}/g" \
    $SCRIPT_DIR/makefile.template > "$2/Makefile"

cp $SCRIPT_DIR/support.cpp.template $SRC_DIR/support.cpp
cp $SCRIPT_DIR/support.hpp.template $INC_DIR/support.hpp
cp $SCRIPT_DIR/main.template $SRC_DIR/main.cpp

if [[ "$1" != "cpp" ]]; then
	exit 0
fi

#only works for cpp for now
for class in "${CLASS_FILES[@]}"; do
	sed -e "s/{{CLASS}}/$class/g" \
		$SCRIPT_DIR/cpp.template > "${SRC_DIR}/$class.${EXTENSION[0]}"
	sed -e "s/{{CLASS}}/$class/g" \
		$SCRIPT_DIR/hpp.template > "${INC_DIR}/$class.${EXTENSION[1]}"
done

cp $SCRIPT_DIR/add_src.bash $2/.add_src.bash
cd $2
chmod 744 .add_src.bash
nohup watch -n 5 ./.add_src.bash >.myscript.log 2>&1 &
